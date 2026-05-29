import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:on_audio_query/on_audio_query.dart' as oaq;
import 'package:permission_handler/permission_handler.dart';

import '../models/song_model.dart';
import '../models/video_model.dart';

class LibraryState {
  final List<SongModel> songs;
  final List<VideoModel> videos;
  final bool isLoading;
  final bool permissionDenied;
  final String? error;

  const LibraryState({
    this.songs = const [],
    this.videos = const [],
    this.isLoading = false,
    this.permissionDenied = false,
    this.error,
  });

  LibraryState copyWith({
    List<SongModel>? songs,
    List<VideoModel>? videos,
    bool? isLoading,
    bool? permissionDenied,
    String? error,
  }) {
    return LibraryState(
      songs: songs ?? this.songs,
      videos: videos ?? this.videos,
      isLoading: isLoading ?? this.isLoading,
      permissionDenied: permissionDenied ?? this.permissionDenied,
      error: error,
    );
  }

  Map<String, List<SongModel>> get albumsMap {
    final map = <String, List<SongModel>>{};
    for (final song in songs) {
      map.putIfAbsent(song.album, () => []).add(song);
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  Map<String, List<SongModel>> get artistsMap {
    final map = <String, List<SongModel>>{};
    for (final song in songs) {
      map.putIfAbsent(song.artist, () => []).add(song);
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  List<SongModel> get recentlyAdded {
    final sorted = [...songs]
      ..sort((a, b) => (b.dateAdded ?? '').compareTo(a.dateAdded ?? ''));
    return sorted.take(50).toList();
  }

  List<SongModel> get mostPlayed {
    final sorted = [...songs]
      ..sort((a, b) => b.playCount.compareTo(a.playCount));
    return sorted.where((s) => s.playCount > 0).take(50).toList();
  }

  List<SongModel> get recentlyPlayed {
    final sorted = [...songs]
      ..sort((a, b) => (b.lastPlayedAt ?? 0).compareTo(a.lastPlayedAt ?? 0));
    return sorted.where((s) => s.lastPlayedAt != null).take(50).toList();
  }

  List<SongModel> search(String query) {
    if (query.isEmpty) return [];
    final q = query.toLowerCase();
    return songs
        .where((s) =>
            s.title.toLowerCase().contains(q) ||
            s.artist.toLowerCase().contains(q) ||
            s.album.toLowerCase().contains(q))
        .toList();
  }

  List<VideoModel> searchVideos(String query) {
    if (query.isEmpty) return [];
    final q = query.toLowerCase();
    return videos
        .where((v) => v.title.toLowerCase().contains(q))
        .toList();
  }
}

class LibraryNotifier extends StateNotifier<LibraryState> {
  static const _favBoxName = 'favourites';
  final oaq.OnAudioQuery _audioQuery = oaq.OnAudioQuery();
  Set<int> _savedFavIds = {};
  Box<bool>? _favBox;

  LibraryNotifier() : super(const LibraryState()) {
    _initAndScan();
  }

  Future<void> _initAndScan() async {
    _favBox = await Hive.openBox<bool>(_favBoxName);
    _savedFavIds = {
      for (final key in _favBox!.keys)
        if (key is int) key,
    };
    await scanLibraryFromQuery();
  }

  Future<void> scanLibraryFromQuery() async {
    state = state.copyWith(isLoading: true, error: null);

    final hasPermission = await _requestPermission();
    if (!hasPermission) {
      state = state.copyWith(isLoading: false, permissionDenied: true);
      return;
    }

    try {
      final rawSongs = await _audioQuery.querySongs(
        sortType: oaq.SongSortType.TITLE,
        orderType: oaq.OrderType.ASC_OR_SMALLER,
        uriType: oaq.UriType.EXTERNAL,
        ignoreCase: true,
      );

      final songs = rawSongs
          .map((s) => SongModel(
                id: s.id,
                title: s.title,
                artist: s.artist ?? 'Unknown Artist',
                album: s.album ?? 'Unknown Album',
                albumId: s.albumId?.toString(),
                uri: s.data,
                duration: s.duration ?? 0,
                size: s.size,
                trackNumber: s.track,
                genre: s.genre,
                dateAdded: s.dateAdded?.toString(),
                isFavourite: _savedFavIds.contains(s.id),
              ))
          .where((s) => s.uri.isNotEmpty && s.duration > 0)
          .toList();

      state = state.copyWith(
        songs: songs,
        isLoading: false,
        permissionDenied: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> _requestPermission() async {
    if (await Permission.audio.isGranted) return true;
    final audioStatus = await Permission.audio.request();
    if (audioStatus.isGranted) return true;
    if (await Permission.storage.isGranted) return true;
    final storageStatus = await Permission.storage.request();
    return storageStatus.isGranted;
  }

  void toggleFavourite(int songId) {
    final updated = state.songs.map((s) {
      if (s.id == songId) {
        final newFav = !s.isFavourite;
        if (newFav) {
          _savedFavIds.add(songId);
          _favBox?.put(songId, true);  // null-safe: box may not yet be open
        } else {
          _savedFavIds.remove(songId);
          _favBox?.delete(songId);
        }
        return s.copyWith(isFavourite: newFav);
      }
      return s;
    }).toList();
    state = state.copyWith(songs: updated);
  }

  void incrementPlayCount(int songId) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final updated = state.songs.map((s) {
      if (s.id == songId) {
        return s.copyWith(playCount: s.playCount + 1, lastPlayedAt: now);
      }
      return s;
    }).toList();
    state = state.copyWith(songs: updated);
  }
}

final libraryProvider =
    StateNotifierProvider<LibraryNotifier, LibraryState>(
  (ref) => LibraryNotifier(),
);
