import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/library_provider.dart';
import '../providers/playlist_provider.dart';
import '../screens/playlist_detail_screen.dart';
import '../widgets/artwork_widget.dart';

class PlaylistsTab extends ConsumerStatefulWidget {
  const PlaylistsTab({super.key});

  @override
  ConsumerState<PlaylistsTab> createState() => _PlaylistsTabState();
}

class _PlaylistsTabState extends ConsumerState<PlaylistsTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final playlists = ref.watch(playlistProvider);
    final library = ref.watch(libraryProvider);
    final songs = library.songs;

    final smartPlaylists = [
      (
        id: 'recently_added',
        name: 'Recently Added',
        songs: library.recentlyAdded,
        icon: Icons.new_releases_rounded,
      ),
      (
        id: 'most_played',
        name: 'Most Played',
        songs: library.mostPlayed,
        icon: Icons.trending_up_rounded,
      ),
      (
        id: 'recently_played',
        name: 'Recently Played',
        songs: library.recentlyPlayed,
        icon: Icons.history_rounded,
      ),
    ];

    return Column(
      children: [
        _buildToolbar(context),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              // Smart playlists row
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: smartPlaylists.length,
                    itemBuilder: (_, i) {
                      final sp = smartPlaylists[i];
                      return _SmartPlaylistCard(
                        name: sp.name,
                        songs: sp.songs,
                        icon: sp.icon,
                      );
                    },
                  ),
                ),
              ),
              const Divider(height: 24, indent: 16, endIndent: 16),
              // User playlists
              if (playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('No playlists yet.\nTap + to create one.',
                        textAlign: TextAlign.center),
                  ),
                )
              else
                ...playlists.map((p) {
                  final playlistSongs = songs
                      .where((s) => p.songIds.contains(s.id))
                      .toList();
                  return _PlaylistTile(
                    name: p.name,
                    songs: playlistSongs,
                    trackCount: p.songIds.length,
                    playlistId: p.id,
                    onDelete: () => ref
                        .read(playlistProvider.notifier)
                        .deletePlaylist(p.id),
                    onRename: (name) => ref
                        .read(playlistProvider.notifier)
                        .renamePlaylist(p.id, name),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          const Icon(Icons.sort_rounded, size: 16),
          const SizedBox(width: 4),
          Text('Name', style: Theme.of(context).textTheme.labelLarge),
          const Spacer(),
          GestureDetector(
            onTap: () => _createPlaylist(context),
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.purple,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createPlaylist(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      ref.read(playlistProvider.notifier).createPlaylist(name);
    }
  }
}

class _SmartPlaylistCard extends StatelessWidget {
  final String name;
  final List<SongModel> songs;
  final IconData icon;

  const _SmartPlaylistCard({
    required this.name,
    required this.songs,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaylistDetailScreen(
            name: name,
            songs: songs,
            isSmartPlaylist: true,
          ),
        ),
      ),
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: songs.isNotEmpty
                    ? _buildCollageArt(songs)
                    : Container(
                        color: const Color(0xFF2C2C3E),
                        child: Icon(icon, color: AppColors.purple, size: 48),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(name,
                style: Theme.of(context).textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            Text('${songs.length} tracks',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildCollageArt(List<SongModel> songs) {
    if (songs.length == 1) {
      return ArtworkWidget(id: songs.first.id, size: 150, borderRadius: 0);
    }
    return GridView.count(
      crossAxisCount: 2,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: songs.take(4).map((s) {
        return ArtworkWidget(id: s.id, size: 75, borderRadius: 0);
      }).toList(),
    );
  }
}

class _PlaylistTile extends StatelessWidget {
  final String name;
  final List<SongModel> songs;
  final int trackCount;
  final String playlistId;
  final VoidCallback onDelete;
  final void Function(String) onRename;

  const _PlaylistTile({
    required this.name,
    required this.songs,
    required this.trackCount,
    required this.playlistId,
    required this.onDelete,
    required this.onRename,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaylistDetailScreen(
            name: name,
            songs: songs,
            playlistId: playlistId,
            isSmartPlaylist: false,
          ),
        ),
      ),
      leading: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: songs.isEmpty
              ? AppColors.purple.withValues(alpha: 0.2)
              : null,
        ),
        child: songs.isEmpty
            ? const Icon(Icons.queue_music_rounded, color: AppColors.purple)
            : ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ArtworkWidget(
                  id: songs.first.id,
                  size: 52,
                  borderRadius: 0,
                ),
              ),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('$trackCount track${trackCount == 1 ? '' : 's'}'),
      trailing: PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert_rounded, size: 18),
        onSelected: (value) {
          if (value == 'delete') onDelete();
          if (value == 'rename') _showRenameDialog(context);
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'rename', child: Text('Rename')),
          const PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }

  Future<void> _showRenameDialog(BuildContext context) async {
    final controller = TextEditingController(text: name);
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) onRename(newName);
  }
}
