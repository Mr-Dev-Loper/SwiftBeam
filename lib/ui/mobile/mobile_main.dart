import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../models/peer.dart';
import '../../core/transfer_service.dart';
import '../shared/settings_dialog.dart';

class MobileMain extends ConsumerStatefulWidget {
  const MobileMain({super.key});

  @override
  ConsumerState<MobileMain> createState() => _MobileMainState();
}

class _MobileMainState extends ConsumerState<MobileMain> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final peersAsync = ref.watch(peersProvider);
    final progressAsync = ref.watch(transferProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("SwiftBeam"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              // TODO: Implement history view for mobile
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => showDialog(
              context: context,
              builder: (context) => const SettingsDialog(),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Pulse Animation Background
          Center(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 300 * _pulseController.value,
                  height: 300 * _pulseController.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 1 - _pulseController.value),
                  ),
                );
              },
            ),
          ),
          
          Column(
            children: [
              const SizedBox(height: 40),
              Text(
                "Searching for devices...",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              
              // Peer List (Horizontal)
              SizedBox(
                height: 150,
                child: peersAsync.when(
                  data: (peers) => ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: peers.length,
                    itemBuilder: (context, index) {
                      final peer = peers[index];
                      return _MobilePeerCard(peer: peer);
                    },
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, s) => Center(child: Text("Error: $e")),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),

          // Progress Overlay
          progressAsync.whenData((progress) {
            if (progress.status == TransferStatus.idle) return const SizedBox.shrink();
            return Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _MobileProgressCard(progress: progress),
            );
          }).value ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _MobilePeerCard extends StatelessWidget {
  final Peer peer;
  const _MobilePeerCard({required this.peer});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              peer.isDesktop ? Icons.desktop_windows : Icons.phone_android,
              size: 30,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            peer.name,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MobileProgressCard extends StatelessWidget {
  final TransferProgress progress;
  const _MobileProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(progress.fileName, style: const TextStyle(fontWeight: FontWeight.bold))),
              Text("${progress.speed.toStringAsFixed(1)} MB/s"),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress.percentage),
        ],
      ),
    );
  }
}
