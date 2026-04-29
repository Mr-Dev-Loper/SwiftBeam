import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/app_providers.dart';
import '../../models/peer.dart';
import '../../core/transfer_service.dart';
import '../shared/settings_dialog.dart';

class DesktopMain extends ConsumerWidget {
  const DesktopMain({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peersAsync = ref.watch(peersProvider);
    final history = ref.watch(historyProvider);
    final progressAsync = ref.watch(transferProgressProvider);

    return Scaffold(
      body: Row(
        children: [
          // Sidebar - History
          Container(
            width: 250,
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "History",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];
                      return ListTile(
                        title: Text(item.fileName),
                        subtitle: Text(item.peerName),
                        trailing: Icon(
                          item.isSuccess ? Icons.check_circle : Icons.error,
                          color: item.isSuccess ? Colors.green : Colors.red,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Main Content
          Expanded(
            child: DropTarget(
              onDragDone: (detail) {
                // Handle drop
                _showPeerSelectionDialog(context, ref, detail.files.first.path);
              },
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Nearby Devices",
                          style: Theme.of(context).textTheme.headlineMedium,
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
                    const SizedBox(height: 20),
                    Expanded(
                      child: peersAsync.when(
                        data: (peers) => GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 1.0,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: peers.length,
                          itemBuilder: (context, index) {
                            final peer = peers[index];
                            return _PeerCard(peer: peer);
                          },
                        ),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (e, s) => Center(child: Text("Error: $e")),
                      ),
                    ),
                    
                    // Active Progress
                    progressAsync.whenData((progress) {
                      if (progress.status == TransferStatus.idle) return const SizedBox.shrink();
                      return _ProgressCard(progress: progress);
                    }).value ?? const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPeerSelectionDialog(BuildContext context, WidgetRef ref, String filePath) {
    final peers = ref.read(peersProvider).value ?? [];
    if (peers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No devices found to share with.")),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Send to which device?"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: peers.length,
            itemBuilder: (context, index) {
              final peer = peers[index];
              return ListTile(
                leading: Icon(peer.isDesktop ? Icons.desktop_windows : Icons.phone_android),
                title: Text(peer.name),
                subtitle: Text(peer.ip),
                onTap: () {
                  ref.read(transferServiceProvider).sendFile(filePath, peer.ip, peer.port);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }


}

class _PeerCard extends ConsumerWidget {
  final Peer peer;
  const _PeerCard({required this.peer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: InkWell(
        onTap: () async {
          final result = await FilePicker.pickFiles();
          if (result != null) {
            final path = result.files.single.path!;
            ref.read(transferServiceProvider).sendFile(path, peer.ip, peer.port);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              peer.isDesktop ? Icons.desktop_windows : Icons.phone_android,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              peer.name,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            Text(
              peer.ip,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final TransferProgress progress;
  const _ProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 24),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text(progress.fileName, style: const TextStyle(fontWeight: FontWeight.bold))),
                Text("${progress.speed.toStringAsFixed(2)} MB/s"),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress.percentage),
          ],
        ),
      ),
    );
  }
}
