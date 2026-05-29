import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart' hide SongModel;

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/library_provider.dart';
import '../screens/album_detail_screen.dart';
import '../widgets/alphabet_scrubber.dart';

class AlbumsTab extends ConsumerStatefulWidget {
  const AlbumsTab({super.key});

  @override
  ConsumerState<AlbumsTab> createState() => _AlbumsTabState();
}

class _AlbumsTabState extends ConsumerState<AlbumsTab>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  bool _isGrid = true;
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final library = ref.watch(libraryProvider);
    final albumsMap = library.albumsMap;

    var entries = albumsMap.entries.toList();
    if (_isSearching && _searchQuery.isNotEmpty) {
      entries = entries
          .where((e) => e.key.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (library.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (entries.isEmpty) {
      return const Center(child: Text('No albums found'));
    }

    return Stack(
      children: [
        Column(
          children: [
            _buildToolbar(context),
            Expanded(
              child: _isGrid
                  ? _buildGrid(entries)
                  : _buildList(entries),
            ),
          ],
        ),
        if (!_isSearching)
          Positioned(
            right: 0,
            top: 56,
            bottom: 100,
            child: AlphabetScrubber(
              onLetterSelected: (l) => _scrollToLetter(l, entries),
              availableLetters: entries
                  .map((e) {
                    final c = e.key.toUpperCase().substring(0, 1);
                    return RegExp(r'[A-Z]').hasMatch(c) ? c : '#';
                  })
                  .toSet()
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          if (_isSearching)
            Expanded(
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search albums...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() {
                      _isSearching = false;
                      _searchQuery = '';
                    }),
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
            )
          else ...[
            const Icon(Icons.sort_rounded, size: 16),
            const SizedBox(width: 4),
            Text('Release', style: Theme.of(context).textTheme.labelLarge),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.search_rounded, size: 22),
              onPressed: () => setState(() => _isSearching = true),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => _isGrid = !_isGrid),
              child: Icon(
                _isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
                size: 22,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid(List<MapEntry<String, List<SongModel>>> entries) {
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 0, 36, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.78,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
      ),
      itemCount: entries.length,
      itemBuilder: (_, i) => _AlbumCard(
        name: entries[i].key,
        songs: entries[i].value,
      ),
    );
  }

  Widget _buildList(List<MapEntry<String, List<SongModel>>> entries) {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: entries.length,
      separatorBuilder: (_, __) => const Divider(height: 0, indent: 76),
      itemBuilder: (_, i) => _AlbumListTile(
        name: entries[i].key,
        songs: entries[i].value,
      ),
    );
  }

  void _scrollToLetter(
      String letter, List<MapEntry<String, List<SongModel>>> entries) {
    for (int i = 0; i < entries.length; i++) {
      final c = entries[i].key.toUpperCase().substring(0, 1);
      final entryLetter = RegExp(r'[A-Z]').hasMatch(c) ? c : '#';
      if (entryLetter == letter) {
        final itemSize = _isGrid ? 220.0 : 72.0;
        final position = _isGrid
            ? (i ~/ 2) * (itemSize + 12) + 56.0
            : i * itemSize + 56.0;
        _scrollController.animateTo(
          position,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
        break;
      }
    }
  }
}

class _AlbumCard extends StatelessWidget {
  final String name;
  final List<SongModel> songs;

  const _AlbumCard({required this.name, required this.songs});

  @override
  Widget build(BuildContext context) {
    final albumId = int.tryParse(songs.first.albumId ?? '') ?? songs.first.id;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AlbumDetailScreen(name: name, songs: songs),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Square artwork that fills the full cell width
          AspectRatio(
            aspectRatio: 1.0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: QueryArtworkWidget(
                id: albumId,
                type: ArtworkType.ALBUM,
                artworkBorder: BorderRadius.zero,
                artworkFit: BoxFit.cover,
                artworkWidth: double.infinity,
                artworkHeight: double.infinity,
                nullArtworkWidget: Container(
                  color: const Color(0xFF2C2C3E),
                  child: const Center(
                    child: Icon(Icons.album_rounded,
                        color: AppColors.purple, size: 56),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: Theme.of(context).textTheme.titleSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${songs.first.artist} · ${songs.length} track${songs.length == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AlbumListTile extends StatelessWidget {
  final String name;
  final List<SongModel> songs;

  const _AlbumListTile({required this.name, required this.songs});

  @override
  Widget build(BuildContext context) {
    final albumId = int.tryParse(songs.first.albumId ?? '') ?? songs.first.id;
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AlbumDetailScreen(name: name, songs: songs),
        ),
      ),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 52,
          height: 52,
          child: QueryArtworkWidget(
            id: albumId,
            type: ArtworkType.ALBUM,
            artworkBorder: BorderRadius.zero,
            artworkFit: BoxFit.cover,
            nullArtworkWidget: Container(
              color: const Color(0xFF2C2C3E),
              child: const Icon(Icons.album_rounded, color: AppColors.purple),
            ),
          ),
        ),
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${songs.first.artist} · ${songs.length} track${songs.length == 1 ? '' : 's'}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
    );
  }
}
