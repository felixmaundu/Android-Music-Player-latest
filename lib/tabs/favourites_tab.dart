import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';

class FavouritesTab extends ConsumerStatefulWidget {
  const FavouritesTab({super.key});

  @override
  ConsumerState<FavouritesTab> createState() => _FavouritesTabState();
}

class _FavouritesTabState extends ConsumerState<FavouritesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final library = ref.watch(libraryProvider);
    final favourites = library.songs.where((s) => s.isFavourite).toList();

    if (library.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (favourites.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border_rounded,
                size: 64,
                color: Theme.of(context).textTheme.bodySmall?.color),
            const SizedBox(height: 16),
            Text('No favourites yet',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Swipe left on any song and tap the heart icon.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: favourites.length,
      separatorBuilder: (_, __) => const Divider(height: 0, indent: 76),
      itemBuilder: (_, i) => SongTile(
        song: favourites[i],
        queue: favourites,
        indexInQueue: i,
      ),
    );
  }
}
