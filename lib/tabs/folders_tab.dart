import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/library_provider.dart';
import '../screens/folder_detail_screen.dart';
import '../widgets/artwork_widget.dart';

class FoldersTab extends ConsumerStatefulWidget {
  const FoldersTab({super.key});

  @override
  ConsumerState<FoldersTab> createState() => _FoldersTabState();
}

class _FoldersTabState extends ConsumerState<FoldersTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final library = ref.watch(libraryProvider);

    if (library.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Group by folder
    final Map<String, List<SongModel>> folders = {};
    for (final song in library.songs) {
      final parts = song.uri.split('/');
      if (parts.length > 1) {
        parts.removeLast();
        final folderName = parts.last;
        folders.putIfAbsent(folderName, () => []).add(song);
      }
    }

    final entries = folders.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    if (entries.isEmpty) {
      return const Center(child: Text('No folders found'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              const Icon(Icons.sort_rounded, size: 16),
              const SizedBox(width: 4),
              Text('Name', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(height: 0, indent: 76),
            itemBuilder: (_, i) => _FolderTile(
              name: entries[i].key,
              songs: entries[i].value,
            ),
          ),
        ),
      ],
    );
  }
}

// ignore: unused_element
String get _ => '';

class _FolderTile extends StatelessWidget {
  final String name;
  final List<SongModel> songs;

  const _FolderTile({required this.name, required this.songs});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FolderDetailScreen(name: name, songs: songs),
        ),
      ),
      leading: Stack(
        children: [
          ArtworkWidget(id: songs.first.id, size: 52, borderRadius: 8),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.darkBg,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.folder_rounded,
                  color: AppColors.purple, size: 12),
            ),
          ),
        ],
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        _buildPath(),
        style: Theme.of(context).textTheme.bodySmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '${songs.length}',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  String _buildPath() {
    final uri = songs.first.uri;
    final parts = uri.split('/');
    if (parts.length > 2) {
      parts.removeLast();
      return '/${parts.skip(1).join('/')}';
    }
    return uri;
  }
}
