import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart' hide SongModel;

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../widgets/song_tile.dart';

class AlbumDetailScreen extends ConsumerWidget {
  final String name;
  final List<SongModel> songs;

  const AlbumDetailScreen({super.key, required this.name, required this.songs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sorted = <SongModel>[...songs]
      ..sort((a, b) => (a.trackNumber ?? 0).compareTo(b.trackNumber ?? 0));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  QueryArtworkWidget(
                    id: int.tryParse(songs.first.albumId ?? '') ?? songs.first.id,
                    type: ArtworkType.ALBUM,
                    artworkBorder: BorderRadius.zero,
                    artworkFit: BoxFit.cover,
                    nullArtworkWidget: Container(
                      color: const Color(0xFF1A1A2E),
                      child: const Icon(Icons.album_rounded,
                          color: AppColors.purple, size: 80),
                    ),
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
            child: _AlbumInfo(songs: songs),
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
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }
}

class _AlbumInfo extends StatelessWidget {
  final List<SongModel> songs;
  const _AlbumInfo({required this.songs});

  @override
  Widget build(BuildContext context) {
    final artist = songs.first.artist;
    final year = songs.first.year;
    final totalDuration = songs.fold<int>(0, (sum, s) => sum + s.duration);
    final dur = Duration(milliseconds: totalDuration);
    final durStr = dur.inHours > 0
        ? '${dur.inHours}h ${dur.inMinutes.remainder(60)}min'
        : '${dur.inMinutes}min';

    return Consumer(
      builder: (context, ref, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(artist,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    [
                      if (year != null) '$year',
                      '${songs.length} tracks',
                      durStr,
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            _buildPlayButton(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton(BuildContext context, WidgetRef ref) {
    return FilledButton.icon(
      onPressed: () {
        final sorted = <SongModel>[...songs]
          ..sort((a, b) => (a.trackNumber ?? 0).compareTo(b.trackNumber ?? 0));
        ref.read(audioHandlerProvider).loadSongs(sorted, 0);
      },
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('Play All'),
    );
  }
}
