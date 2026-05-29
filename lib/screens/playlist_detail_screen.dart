import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/artwork_widget.dart';
import '../widgets/song_tile.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  final String name;
  final List<SongModel> songs;
  final String? playlistId;
  final bool isSmartPlaylist;

  const PlaylistDetailScreen({
    super.key,
    required this.name,
    required this.songs,
    this.playlistId,
    this.isSmartPlaylist = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  songs.isNotEmpty
                      ? _PlaylistArtwork(songs: songs)
                      : Container(
                          color: const Color(0xFF1A1A2E),
                          child: const Icon(Icons.queue_music_rounded,
                              color: AppColors.purple, size: 64),
                        ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${songs.length} track${songs.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  if (songs.isNotEmpty) ...[
                    IconButton(
                      icon: const Icon(Icons.shuffle_rounded),
                      onPressed: () {
                        final handler = ref.read(audioHandlerProvider);
                        final shuffled = [...songs]..shuffle();
                        handler.loadSongs(shuffled, 0);
                      },
                    ),
                    FilledButton.icon(
                      onPressed: () =>
                          ref.read(audioHandlerProvider).loadSongs(songs, 0),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Play'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (songs.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Text('No songs in this playlist.\nAdd songs from the library.', textAlign: TextAlign.center),
              ),
            )
          else if (!isSmartPlaylist && playlistId != null)
            SliverReorderableList(
              itemCount: songs.length,
              onReorder: (oldIndex, newIndex) {
                ref.read(playlistProvider.notifier).reorderPlaylistSongs(
                    playlistId!, oldIndex, newIndex);
              },
              proxyDecorator: (child, _, __) => Material(
                elevation: 8,
                shadowColor: AppColors.purple.withValues(alpha: 0.4),
                child: child,
              ),
              itemBuilder: (_, i) => ReorderableDragStartListener(
                key: ValueKey('${songs[i].id}_$i'),
                index: i,
                child: SongTile(
                  song: songs[i],
                  queue: songs,
                  indexInQueue: i,
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => SongTile(
                  song: songs[i],
                  queue: songs,
                  indexInQueue: i,
                ),
                childCount: songs.length,
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }
}

class _PlaylistArtwork extends StatelessWidget {
  final List<SongModel> songs;
  const _PlaylistArtwork({required this.songs});

  @override
  Widget build(BuildContext context) {
    if (songs.length == 1) {
      return ArtworkWidget(id: songs.first.id, size: 300, borderRadius: 0, fit: BoxFit.cover);
    }
    return GridView.count(
      crossAxisCount: 2,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: songs.take(4).map((s) {
        return ArtworkWidget(id: s.id, size: 150, borderRadius: 0, fit: BoxFit.cover);
      }).toList(),
    );
  }
}
