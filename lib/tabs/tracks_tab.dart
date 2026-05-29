import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../widgets/alphabet_scrubber.dart';
import '../widgets/song_tile.dart';

class TracksTab extends ConsumerStatefulWidget {
  const TracksTab({super.key});

  @override
  ConsumerState<TracksTab> createState() => _TracksTabState();
}

class _TracksTabState extends ConsumerState<TracksTab>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  final Map<String, double> _letterPositions = {};
  SortType _sortType = SortType.name;
  bool _sortAscending = true;
  bool _isSearching = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final library = ref.watch(libraryProvider);

    if (library.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (library.permissionDenied) {
      return _PermissionDeniedView(
        onRetry: () => ref.read(libraryProvider.notifier).scanLibraryFromQuery(),
      );
    }

    if (library.error != null) {
      return _ErrorView(error: library.error!, onRetry: () => ref.read(libraryProvider.notifier).scanLibraryFromQuery());
    }

    var songs = <SongModel>[...library.songs];
    if (_isSearching && _searchQuery.isNotEmpty) {
      songs = library.search(_searchQuery);
    } else {
      songs = _sortSongs(songs);
    }

    if (songs.isEmpty) {
      return _EmptyView(
        icon: Icons.music_off_rounded,
        message: _isSearching ? 'No results for "$_searchQuery"' : 'No music found on your device',
      );
    }

    _computeLetterPositions(songs);

    return Stack(
      children: [
        Column(
          children: [
            _buildToolbar(context, library.songs.length),
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.only(bottom: 100),
                itemCount: songs.length,
                separatorBuilder: (_, __) => const Divider(height: 0, indent: 76),
                itemBuilder: (_, i) => SongTile(
                  song: songs[i],
                  queue: songs,
                  indexInQueue: i,
                ),
              ),
            ),
          ],
        ),
        if (!_isSearching)
          Positioned(
            right: 0,
            top: 56,
            bottom: 100,
            child: AlphabetScrubber(
              onLetterSelected: _scrollToLetter,
              availableLetters: _letterPositions.keys.toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context, int totalCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          if (_isSearching) ...[
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search tracks...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isSearching = false;
                        _searchQuery = '';
                        _searchController.clear();
                      });
                    },
                    child: const Icon(Icons.close, size: 20),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkCard
                      : AppColors.lightCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
          ] else ...[
            GestureDetector(
              onTap: _showSortOptions,
              child: Row(
                children: [
                  const Icon(Icons.sort_rounded, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _sortType.label,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Icon(
                    _sortAscending ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    size: 16,
                  ),
                ],
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.search_rounded, size: 22),
              onPressed: () => setState(() => _isSearching = true),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 12),
            _buildShuffleButton(),
            const SizedBox(width: 8),
            _buildPlayAllButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildShuffleButton() {
    return GestureDetector(
      onTap: () {
        final library = ref.read(libraryProvider);
        final songs = _sortSongs(<SongModel>[...library.songs]);
        if (songs.isEmpty) return;
        final handler = ref.read(audioHandlerProvider);
        final startIndex = (DateTime.now().millisecondsSinceEpoch % songs.length).toInt();
        handler.loadSongs(songs, startIndex);
        handler.toggleShuffleMode();
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.darkDivider),
        ),
        child: const Icon(Icons.shuffle_rounded, size: 18),
      ),
    );
  }

  Widget _buildPlayAllButton() {
    return GestureDetector(
      onTap: () {
        final library = ref.read(libraryProvider);
        final songs = _sortSongs(<SongModel>[...library.songs]);
        if (songs.isEmpty) return;
        ref.read(audioHandlerProvider).loadSongs(songs, 0);
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.purple,
        ),
        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
      ),
    );
  }

  List<SongModel> _sortSongs(List<SongModel> songs) {
    switch (_sortType) {
      case SortType.name:
        songs.sort((a, b) => _sortAscending
            ? a.title.compareTo(b.title)
            : b.title.compareTo(a.title));
        break;
      case SortType.artist:
        songs.sort((a, b) => _sortAscending
            ? a.artist.compareTo(b.artist)
            : b.artist.compareTo(a.artist));
        break;
      case SortType.album:
        songs.sort((a, b) => _sortAscending
            ? a.album.compareTo(b.album)
            : b.album.compareTo(a.album));
        break;
      case SortType.duration:
        songs.sort((a, b) => _sortAscending
            ? a.duration.compareTo(b.duration)
            : b.duration.compareTo(a.duration));
        break;
      case SortType.dateAdded:
        songs.sort((a, b) => _sortAscending
            ? (a.dateAdded ?? '').compareTo(b.dateAdded ?? '')
            : (b.dateAdded ?? '').compareTo(a.dateAdded ?? ''));
        break;
    }
    return songs;
  }

  void _computeLetterPositions(List songs) {
    _letterPositions.clear();
    const itemHeight = 65.0;
    const toolbarHeight = 56.0;

    for (int i = 0; i < songs.length; i++) {
      final firstChar = songs[i].title.toUpperCase().substring(0, 1);
      final letter = RegExp(r'[A-Z]').hasMatch(firstChar) ? firstChar : '#';
      if (!_letterPositions.containsKey(letter)) {
        _letterPositions[letter] = toolbarHeight + i * itemHeight;
      }
    }
  }

  void _scrollToLetter(String letter) {
    final position = _letterPositions[letter];
    if (position != null && _scrollController.hasClients) {
      _scrollController.animateTo(
        position,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkCard
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Text('Sort By', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...SortType.values.map((s) => ListTile(
                  title: Text(s.label),
                  trailing: _sortType == s
                      ? Icon(
                          _sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          color: AppColors.purple,
                          size: 18,
                        )
                      : null,
                  onTap: () {
                    setState(() {
                      if (_sortType == s) {
                        _sortAscending = !_sortAscending;
                      } else {
                        _sortType = s;
                        _sortAscending = true;
                      }
                    });
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

enum SortType {
  name('Name'),
  artist('Artist'),
  album('Album'),
  duration('Duration'),
  dateAdded('Date Added');

  final String label;
  const SortType(this.label);
}

class _PermissionDeniedView extends StatelessWidget {
  final VoidCallback onRetry;
  const _PermissionDeniedView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_off_rounded, size: 64,
                color: Theme.of(context).textTheme.bodyMedium?.color),
            const SizedBox(height: 16),
            Text('Storage permission required',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Muzica needs access to your music files to play them.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.folder_open_rounded),
              label: const Text('Grant Permission'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48),
          const SizedBox(height: 12),
          Text('Error: $error', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyView({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Theme.of(context).textTheme.bodySmall?.color),
          const SizedBox(height: 12),
          Text(message, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
