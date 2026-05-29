import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../providers/audio_provider.dart';
import '../widgets/artwork_widget.dart';
import '../widgets/wave_bars.dart';

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queueAsync = ref.watch(queueStateProvider);
    final playingAsync = ref.watch(playingStreamProvider);
    final isPlaying = playingAsync.valueOrNull ?? false;
    final handler = ref.read(audioHandlerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Queue'),
        actions: [
          TextButton(
            onPressed: () {
              // Clear queue except current
              final state = ref.read(queueStateProvider).valueOrNull;
              if (state != null && state.currentIndex != null) {
                final current = state.queue[state.currentIndex!];
                handler.loadSongs([current], 0);
              }
            },
            child: const Text('Clear'),
          ),
        ],
      ),
      body: queueAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (queueState) {
          if (queueState.queue.isEmpty) {
            return const Center(child: Text('Queue is empty'));
          }

          return ReorderableListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: queueState.queue.length,
            onReorder: (oldIndex, newIndex) {
              handler.reorderQueue(oldIndex, newIndex);
            },
            proxyDecorator: (child, index, animation) {
              return Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                shadowColor: AppColors.purple.withValues(alpha: 0.4),
                child: child,
              );
            },
            itemBuilder: (_, i) {
              final song = queueState.queue[i];
              final isCurrent = queueState.currentIndex == i;

              return Dismissible(
                key: ValueKey('queue_${song.id}_$i'),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => handler.removeFromQueue(i),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete_rounded, color: Colors.white),
                ),
                child: ListTile(
                  key: ValueKey('tile_${song.id}_$i'),
                  onTap: () => handler.skipToIndex(i),
                  tileColor: isCurrent
                      ? AppColors.purple.withValues(alpha: 0.12)
                      : null,
                  leading: Stack(
                    children: [
                      ArtworkWidget(id: song.id, size: 48, borderRadius: 8),
                      if (isCurrent)
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black45,
                          ),
                          child: Center(
                            child: WaveBars(
                              isPlaying: isPlaying,
                              color: Colors.white,
                              barCount: 4,
                              width: 22,
                              height: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: isCurrent ? AppColors.purple : null,
                    ),
                  ),
                  subtitle: Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        song.durationFormatted,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.drag_handle_rounded, size: 22, color: Colors.grey),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
