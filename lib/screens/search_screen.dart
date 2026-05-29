import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../models/video_model.dart';
import '../providers/library_provider.dart';
import '../screens/video_player_screen.dart';
import '../widgets/artwork_widget.dart';
import '../widgets/song_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider);

    final songs = _query.isNotEmpty ? library.search(_query) : <SongModel>[];
    final videos = _query.isNotEmpty ? library.searchVideos(_query) : <VideoModel>[];

    // Group search results by type
    final albumResults = _query.isNotEmpty
        ? library.albumsMap.entries
            .where((e) =>
                e.key.toLowerCase().contains(_query.toLowerCase()))
            .toList()
        : [];
    final artistResults = _query.isNotEmpty
        ? library.artistsMap.entries
            .where((e) =>
                e.key.toLowerCase().contains(_query.toLowerCase()))
            .toList()
        : [];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Songs, albums, artists...',
            hintStyle: Theme.of(context).textTheme.bodyMedium,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: _query.isEmpty
          ? _buildEmptyState(context)
          : _buildResults(
              context, songs, videos, albumResults, artistResults),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_rounded,
              size: 64,
              color: Theme.of(context).textTheme.bodySmall?.color),
          const SizedBox(height: 16),
          Text('Search your music',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Find songs, albums, and artists.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, List<SongModel> songs,
      List<VideoModel> videos, List albumResults, List artistResults) {
    final hasResults = songs.isNotEmpty ||
        videos.isNotEmpty ||
        albumResults.isNotEmpty ||
        artistResults.isNotEmpty;

    if (!hasResults) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded, size: 48),
            const SizedBox(height: 12),
            Text('No results for "$_query"',
                style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        // Songs section
        if (songs.isNotEmpty) ...[
          _SectionHeader(title: 'Songs', count: songs.length),
          ...songs.take(10).map((s) => SongTile(
                song: s,
                queue: songs,
                indexInQueue: songs.indexOf(s),
              )),
          if (songs.length > 10)
            ListTile(
              onTap: () {},
              title: Text('See all ${songs.length} songs',
                  style: const TextStyle(color: AppColors.purple)),
            ),
        ],
        // Albums section
        if (albumResults.isNotEmpty) ...[
          _SectionHeader(title: 'Albums', count: albumResults.length),
          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: albumResults.take(10).length,
              itemBuilder: (_, i) {
                final entry = albumResults[i];
                final songs = entry.value as List<SongModel>;
                return _CompactCard(
                  id: songs.first.id,
                  title: entry.key as String,
                  subtitle: songs.first.artist,
                );
              },
            ),
          ),
        ],
        // Artists section
        if (artistResults.isNotEmpty) ...[
          _SectionHeader(title: 'Artists', count: artistResults.length),
          ...artistResults.take(5).map((e) {
            final songList = e.value as List<SongModel>;
            return ListTile(
              leading: ArtworkWidget(
                  id: songList.first.id, size: 48, borderRadius: 24),
              title: Text(e.key as String),
              subtitle: Text('${songList.length} tracks'),
            );
          }),
        ],
        // Videos section
        if (videos.isNotEmpty) ...[
          _SectionHeader(title: 'Videos', count: videos.length),
          ...videos.take(5).map((v) => ListTile(
                leading: Container(
                  width: 80,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFF2C2C3E),
                  ),
                  child: const Icon(Icons.play_circle_outline_rounded,
                      color: AppColors.purple),
                ),
                title: Text(v.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(v.durationFormatted),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => VideoPlayerScreen(video: v)),
                ),
              )),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.purple.withValues(alpha: 0.2),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: AppColors.purple,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactCard extends StatelessWidget {
  final int id;
  final String title;
  final String subtitle;

  const _CompactCard(
      {required this.id, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ArtworkWidget(id: id, size: 100, borderRadius: 0),
          ),
          const SizedBox(height: 4),
          Text(title,
              style: Theme.of(context).textTheme.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          Text(subtitle,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
