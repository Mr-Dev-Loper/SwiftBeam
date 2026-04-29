import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:path/path.dart' as p;
import '../models/file_metadata.dart';

enum TransferStatus { idle, connecting, sending, receiving, completed, failed }

class TransferProgress {
  final String fileName;
  final int totalSize;
  final int transferredSize;
  final double speed; // MB/s
  final TransferStatus status;
  final String? error;

  TransferProgress({
    required this.fileName,
    required this.totalSize,
    required this.transferredSize,
    required this.speed,
    required this.status,
    this.error,
  });

  double get percentage => totalSize == 0 ? 0 : transferredSize / totalSize;
}

class TransferService {
  ServerSocket? _serverSocket;
  final _progressController = StreamController<TransferProgress>.broadcast();
  Stream<TransferProgress> get progressStream => _progressController.stream;

  // Start listening for incoming transfers
  Future<void> startServer(int port, String saveDir) async {
    _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
    _serverSocket!.listen((socket) => _handleIncomingConnection(socket, saveDir));
  }

  void _handleIncomingConnection(Socket socket, String saveDir) async {
    try {
      // 1. Read Metadata Header
      // We expect the first line to be the JSON metadata
      final firstLineCompleter = Completer<String>();
      String buffer = "";
      
      final subscription = socket.listen((data) {
        buffer += utf8.decode(data, allowMalformed: true);
        if (buffer.contains('\n')) {
          final parts = buffer.split('\n');
          firstLineCompleter.complete(parts[0]);
        }
      });

      final headerJson = await firstLineCompleter.future;
      final metadata = FileMetadata.decode(headerJson);
      
      // 2. Accept/Decline (For now auto-accept, but we'll add UI hook later)
      socket.write("ACK\n");

      // 3. Receive File Data
      final file = File(p.join(saveDir, metadata.name));
      final ios = file.openWrite();
      
      int received = 0;
      final startTime = DateTime.now();

      // Reset subscription to handle raw data
      await subscription.cancel();
      
      await socket.forEach((data) {
        ios.add(data);
        received += data.length;
        
        final elapsed = DateTime.now().difference(startTime).inMilliseconds;
        final speed = elapsed > 0 ? (received / 1024 / 1024) / (elapsed / 1000) : 0.0;

        _progressController.add(TransferProgress(
          fileName: metadata.name,
          totalSize: metadata.size,
          transferredSize: received,
          speed: speed,
          status: TransferStatus.receiving,
        ));
      });

      await ios.close();
      _progressController.add(TransferProgress(
        fileName: metadata.name,
        totalSize: metadata.size,
        transferredSize: metadata.size,
        speed: 0,
        status: TransferStatus.completed,
      ));
    } catch (e) {
      _progressController.add(TransferProgress(
        fileName: "Unknown",
        totalSize: 0,
        transferredSize: 0,
        speed: 0,
        status: TransferStatus.failed,
        error: e.toString(),
      ));
    } finally {
      socket.destroy();
    }
  }

  Future<void> sendFile(String filePath, String ip, int port) async {
    final file = File(filePath);
    final size = await file.length();
    final name = p.basename(filePath);
    final metadata = FileMetadata(name: name, size: size);

    try {
      final socket = await Socket.connect(ip, port, timeout: const Duration(seconds: 5));
      
      // 1. Send Header
      socket.write("${metadata.encode()}\n");

      // 2. Wait for ACK
      // (Simplified ACK wait)
      
      // 3. Stream File
      final stream = file.openRead();
      int sent = 0;
      final startTime = DateTime.now();

      await for (var data in stream) {
        socket.add(data);
        sent += data.length;
        
        final elapsed = DateTime.now().difference(startTime).inMilliseconds;
        final speed = elapsed > 0 ? (sent / 1024 / 1024) / (elapsed / 1000) : 0.0;

        _progressController.add(TransferProgress(
          fileName: name,
          totalSize: size,
          transferredSize: sent,
          speed: speed,
          status: TransferStatus.sending,
        ));
      }

      await socket.flush();
      socket.destroy();
      
      _progressController.add(TransferProgress(
        fileName: name,
        totalSize: size,
        transferredSize: size,
        speed: 0,
        status: TransferStatus.completed,
      ));
    } catch (e) {
       _progressController.add(TransferProgress(
        fileName: name,
        totalSize: size,
        transferredSize: 0,
        speed: 0,
        status: TransferStatus.failed,
        error: e.toString(),
      ));
    }
  }

  void stopServer() {
    _serverSocket?.close();
  }
}
