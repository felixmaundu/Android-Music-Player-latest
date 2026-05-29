import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../widgets/song_tile.dart';

class FolderDetailScreen extends ConsumerWidget {
  final String name;
  final List<SongModel> songs;

  const FolderDetailScreen(
      {super.key, required this.name, required this.songs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow_rounded),
            onPressed: () =>
                ref.read(audioHandlerProvider).loadSongs(songs, 0),
          ),
          IconButton(
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: () {
              final handler = ref.read(audioHandlerProvider);
              final shuffled = [...songs]..shuffle();
              handler.loadSongs(shuffled, 0);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text(
              _buildPath(songs.first.uri),
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: songs.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 0, indent: 76),
              itemBuilder: (_, i) => SongTile(
                song: songs[i],
                queue: songs,
                indexInQueue: i,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildPath(String uri) {
    final parts = uri.split('/');
    parts.removeLast();
    return parts.join('/');
  }
}
