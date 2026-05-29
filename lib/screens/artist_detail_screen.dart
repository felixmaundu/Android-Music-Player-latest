import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../widgets/artwork_widget.dart';
import '../widgets/song_tile.dart';

class ArtistDetailScreen extends ConsumerWidget {
  final String name;
  final List<SongModel> songs;

  const ArtistDetailScreen(
      {super.key, required this.name, required this.songs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = <String, List<SongModel>>{};
    for (final s in songs) {
      albums.putIfAbsent(s.album, () => []).add(s);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ArtworkWidget(
                    id: songs.first.id,
                    size: 300,
                    borderRadius: 0,
                    fit: BoxFit.cover,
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
                      '${albums.length} album${albums.length == 1 ? '' : 's'} · ${songs.length} track${songs.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () =>
                        ref.read(audioHandlerProvider).loadSongs(songs, 0),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play All'),
                  ),
                ],
              ),
            ),
          ),
          // Albums
          ...albums.entries.map((entry) => _buildAlbumSection(
                context,
                entry.key,
                entry.value,
              )),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }

  Widget _buildAlbumSection(
      BuildContext context, String album, List<SongModel> albumSongs) {
    final sorted = <SongModel>[...albumSongs]
      ..sort((a, b) => (a.trackNumber ?? 0).compareTo(b.trackNumber ?? 0));

    return SliverMainAxisGroup(slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Row(
            children: [
              ArtworkWidget(
                  id: albumSongs.first.id, size: 44, borderRadius: 8),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(album,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(
                      '${albumSongs.first.year != null ? '${albumSongs.first.year} · ' : ''}${albumSongs.length} tracks',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => SongTile(
            song: sorted[i],
            queue: sorted,
            indexInQueue: i,
            showIndex: true,
            displayIndex: i + 1,
          ),
          childCount: sorted.length,
        ),
      ),
    ]);
  }
}
