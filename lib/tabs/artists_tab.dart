import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../providers/library_provider.dart';
import '../screens/artist_detail_screen.dart';
import '../widgets/alphabet_scrubber.dart';
import '../widgets/artwork_widget.dart';

class ArtistsTab extends ConsumerStatefulWidget {
  const ArtistsTab({super.key});

  @override
  ConsumerState<ArtistsTab> createState() => _ArtistsTabState();
}

class _ArtistsTabState extends ConsumerState<ArtistsTab>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final library = ref.watch(libraryProvider);
    final artistsMap = library.artistsMap;

    var entries = artistsMap.entries.toList();
    if (_isSearching && _searchQuery.isNotEmpty) {
      entries = entries
          .where((e) => e.key.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (library.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (entries.isEmpty) {
      return const Center(child: Text('No artists found'));
    }

    return Stack(
      children: [
        Column(
          children: [
            _buildToolbar(context),
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.only(bottom: 100),
                itemCount: entries.length,
                separatorBuilder: (_, __) => const Divider(height: 0, indent: 76),
                itemBuilder: (_, i) => _ArtistTile(
                  name: entries[i].key,
                  songs: entries[i].value,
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
                  hintText: 'Search artists...',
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
            Text('Name', style: Theme.of(context).textTheme.labelLarge),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.search_rounded, size: 22),
              onPressed: () => setState(() => _isSearching = true),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }

  void _scrollToLetter(
      String letter, List<MapEntry<String, List<SongModel>>> entries) {
    for (int i = 0; i < entries.length; i++) {
      final c = entries[i].key.toUpperCase().substring(0, 1);
      final entryLetter = RegExp(r'[A-Z]').hasMatch(c) ? c : '#';
      if (entryLetter == letter) {
        _scrollController.animateTo(
          i * 72.0 + 56.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
        break;
      }
    }
  }
}

class _ArtistTile extends StatelessWidget {
  final String name;
  final List<SongModel> songs;

  const _ArtistTile({required this.name, required this.songs});

  @override
  Widget build(BuildContext context) {
    final albumCount = songs.map((s) => s.album).toSet().length;
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArtistDetailScreen(name: name, songs: songs),
        ),
      ),
      leading: ArtworkWidget(id: songs.first.id, size: 52, borderRadius: 26),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '$albumCount album${albumCount == 1 ? '' : 's'} | ${songs.length} track${songs.length == 1 ? '' : 's'}',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
    );
  }
}
