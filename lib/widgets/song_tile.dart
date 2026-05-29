import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../providers/playlist_provider.dart';
import 'artwork_widget.dart';
import 'wave_bars.dart';

class SongTile extends ConsumerWidget {
  final SongModel song;
  final List<SongModel> queue;
  final int indexInQueue;
  final VoidCallback? onTap;
  final bool showIndex;
  final int? displayIndex;

  const SongTile({
    super.key,
    required this.song,
    required this.queue,
    required this.indexInQueue,
    this.onTap,
    this.showIndex = false,
    this.displayIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentSong = ref.watch(currentSongProvider);
    final playingAsync = ref.watch(playingStreamProvider);
    final isCurrentSong = currentSong?.id == song.id;
    final isPlaying = isCurrentSong && (playingAsync.valueOrNull ?? false);

    return Slidable(
      key: ValueKey(song.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.55,
        children: [
          SlidableAction(
            onPressed: (_) => _playNext(ref, context),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            icon: Icons.queue_play_next_rounded,
            label: 'Next',
            borderRadius: BorderRadius.zero,
          ),
          SlidableAction(
            onPressed: (_) => _addToPlaylist(ref, context),
            backgroundColor: const Color(0xFF5856D6),
            foregroundColor: Colors.white,
            icon: Icons.playlist_add_rounded,
            label: 'Playlist',
            borderRadius: BorderRadius.zero,
          ),
          SlidableAction(
            onPressed: (_) => _toggleFavourite(ref),
            backgroundColor: song.isFavourite ? Colors.red : const Color(0xFF636366),
            foregroundColor: Colors.white,
            icon: song.isFavourite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: song.isFavourite ? 'Unfav' : 'Fav',
            borderRadius: BorderRadius.zero,
          ),
        ],
      ),
      child: _buildTile(context, ref, theme, isDark, isCurrentSong, isPlaying),
    );
  }

  Widget _buildTile(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    bool isDark,
    bool isCurrentSong,
    bool isPlaying,
  ) {
    return InkWell(
      onTap: onTap ?? () => _playSong(ref),
      onLongPress: () => _showOptions(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // Leading: artwork or index
            _buildLeading(isCurrentSong, isPlaying),
            const SizedBox(width: 12),
            // Song info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isCurrentSong ? Theme.of(context).colorScheme.primary : null,
                      fontWeight:
                          isCurrentSong ? FontWeight.w700 : FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    song.artist,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isCurrentSong
                          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.7)
                          : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Duration or wave bars
            if (isPlaying)
              WaveBars(
                isPlaying: true,
                color: Theme.of(context).colorScheme.primary,
                barCount: 4,
                width: 22,
                height: 16,
              )
            else
              Text(
                song.durationFormatted,
                style: theme.textTheme.labelMedium,
              ),
            const SizedBox(width: 8),
            // Menu button
            GestureDetector(
              onTap: () => _showOptions(context, ref),
              child: Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeading(bool isCurrentSong, bool isPlaying) {
    if (showIndex && !isCurrentSong) {
      return SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Text(
            '${displayIndex ?? indexInQueue + 1}',
            style: const TextStyle(
              color: AppColors.darkTextSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
    return Stack(
      children: [
        ArtworkWidget(id: song.id, size: 48, borderRadius: 8),
        if (isCurrentSong)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.black.withValues(alpha: 0.4),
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
    );
  }

  void _playSong(WidgetRef ref) {
    final handler = ref.read(audioHandlerProvider);
    handler.loadSongs(queue, indexInQueue);
    ref.read(libraryProvider.notifier).incrementPlayCount(song.id);
  }

  void _playNext(WidgetRef ref, BuildContext context) {
    ref.read(audioHandlerProvider).playNext(song);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${song.title}" added to play next'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleFavourite(WidgetRef ref) {
    ref.read(libraryProvider.notifier).toggleFavourite(song.id);
  }

  void _addToPlaylist(WidgetRef ref, BuildContext context) {
    _showAddToPlaylistSheet(context, ref);
  }

  void _showOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkCard
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SongOptionsSheet(song: song, ref: ref, queue: queue, indexInQueue: indexInQueue),
    );
  }

  void _showAddToPlaylistSheet(BuildContext context, WidgetRef ref) {
    final playlists = ref.read(playlistProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkCard
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddToPlaylistSheet(song: song, playlists: playlists, ref: ref),
    );
  }
}

class _SongOptionsSheet extends StatelessWidget {
  final SongModel song;
  final WidgetRef ref;
  final List<SongModel> queue;
  final int indexInQueue;

  const _SongOptionsSheet({
    required this.song,
    required this.ref,
    required this.queue,
    required this.indexInQueue,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ArtworkWidget(id: song.id, size: 52, borderRadius: 10),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(song.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text(song.artist,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 24),
          _option(context, Icons.queue_play_next_rounded, 'Play Next', () {
            ref.read(audioHandlerProvider).playNext(song);
            Navigator.pop(context);
          }),
          _option(context, Icons.playlist_add_rounded, 'Add to Playlist', () {
            Navigator.pop(context);
            // handled by parent
          }),
          _option(
            context,
            song.isFavourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            song.isFavourite ? 'Remove from Favourites' : 'Add to Favourites',
            () {
              ref.read(libraryProvider.notifier).toggleFavourite(song.id);
              Navigator.pop(context);
            },
            color: song.isFavourite ? Colors.red : null,
          ),
          _option(context, Icons.share_rounded, 'Share', () {
            Navigator.pop(context);
          }),
          _option(context, Icons.info_outline_rounded, 'Song Info', () {
            Navigator.pop(context);
            _showSongInfo(context);
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, IconData icon, String label,
      VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Theme.of(context).colorScheme.primary, size: 22),
      title: Text(label,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: color)),
      onTap: onTap,
    );
  }

  void _showSongInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Song Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _info('Title', song.title),
            _info('Artist', song.artist),
            _info('Album', song.album),
            _info('Duration', song.durationFormatted),
            if (song.year != null) _info('Year', '${song.year}'),
            if (song.genre != null) _info('Genre', song.genre!),
            if (song.size != null)
              _info('Size', '${(song.size! / 1024 / 1024).toStringAsFixed(1)} MB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextSecondary,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _AddToPlaylistSheet extends StatelessWidget {
  final SongModel song;
  final List playlists;
  final WidgetRef ref;

  const _AddToPlaylistSheet({
    required this.song,
    required this.playlists,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('Add to Playlist',
                    style: Theme.of(context).textTheme.headlineSmall),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _createNew(context),
                  icon: const Icon(Icons.add),
                  label: const Text('New'),
                ),
              ],
            ),
          ),
          const Divider(height: 8),
          if (playlists.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No playlists yet. Create one!'),
            )
          else
            ...playlists.map((p) => ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.queue_music_rounded,
                        color: Theme.of(context).colorScheme.primary),
                  ),
                  title: Text(p.name),
                  subtitle: Text('${p.trackCount} tracks'),
                  onTap: () {
                    ref
                        .read(playlistProvider.notifier)
                        .addSongToPlaylist(p.id, song.id);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added to "${p.name}"'),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                )),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _createNew(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Playlist'),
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
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      final playlist =
          await ref.read(playlistProvider.notifier).createPlaylist(name);
      await ref
          .read(playlistProvider.notifier)
          .addSongToPlaylist(playlist.id, song.id);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added to "$name"'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
