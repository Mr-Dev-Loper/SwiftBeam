import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/discovery_service.dart';
import '../core/transfer_service.dart';
import '../models/peer.dart';
import '../models/transfer_history.dart';

// Services
final discoveryServiceProvider = Provider((ref) => DiscoveryService());
final transferServiceProvider = Provider((ref) => TransferService());

// State
final peersProvider = StreamProvider<List<Peer>>((ref) {
  final discovery = ref.watch(discoveryServiceProvider);
  return discovery.peerStream;
});

final transferProgressProvider = StreamProvider<TransferProgress>((ref) {
  final transfer = ref.watch(transferServiceProvider);
  
  // Listen to progress to update history
  transfer.progressStream.listen((progress) {
    if (progress.status == TransferStatus.completed || progress.status == TransferStatus.failed) {
      ref.read(historyProvider.notifier).add(TransferHistory(
        id: const Uuid().v4(),
        fileName: progress.fileName,
        fileSize: progress.totalSize,
        peerName: "Remote Device", // We should ideally pass peer info to transfer service
        timestamp: DateTime.now(),
        isSuccess: progress.status == TransferStatus.completed,
        type: progress.status == TransferStatus.sending ? TransferType.sent : TransferType.received,
      ));
    }
  });

  return transfer.progressStream;
});

// Settings & Preferences
final friendlyNameProvider = StateProvider<String>((ref) => "SwiftBeam Device");

// History (Managed as a simple list for now, could be persisted)
final historyProvider = StateNotifierProvider<HistoryNotifier, List<TransferHistory>>((ref) {
  return HistoryNotifier();
});

class HistoryNotifier extends StateNotifier<List<TransferHistory>> {
  HistoryNotifier() : super([]);

  void add(TransferHistory entry) {
    state = [entry, ...state];
  }
}
