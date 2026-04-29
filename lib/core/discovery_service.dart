import 'dart:async';
import 'dart:io';
import 'package:nsd/nsd.dart';
import '../models/peer.dart';

class DiscoveryService {
  static const String serviceType = '_swiftbeam._tcp';
  Registration? _registration;
  Discovery? _discovery;
  
  final _peerController = StreamController<List<Peer>>.broadcast();
  Stream<List<Peer>> get peerStream => _peerController.stream;
  
  final Map<String, Peer> _peers = {};

  Future<void> start({
    required String name,
    required int port,
    required bool isDesktop,
  }) async {
    // 1. Register this device
    _registration = await register(Service(
      name: name,
      type: serviceType,
      port: port,
      txt: {
        'id': name, // Simple ID for now
        'isDesktop': isDesktop.toString(),
      },
    ));

    // 2. Start discovery
    _discovery = await startDiscovery(serviceType);
    _discovery?.addListener(() {
      _updatePeers(_discovery!.services);
    });
  }

  void _updatePeers(Iterable<Service> services) {
    _peers.clear();
    for (var service in services) {
      if (service.name == _registration?.service.name) continue;
      
      final ip = service.addresses?.first.address;
      if (ip == null) continue;

      final isDesktop = service.txt?['isDesktop'] == 'true';
      
      _peers[service.name!] = Peer(
        id: service.name!,
        name: service.name!,
        ip: ip,
        port: service.port ?? 8080,
        isDesktop: isDesktop,
      );
    }
    _peerController.add(_peers.values.toList());
  }

  Future<void> stop() async {
    if (_registration != null) await unregister(_registration!);
    if (_discovery != null) await stopDiscovery(_discovery!);
    _peers.clear();
    _peerController.add([]);
  }
}
