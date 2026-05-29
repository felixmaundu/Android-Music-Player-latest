import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/playlist_model.dart';

class PlaylistNotifier extends StateNotifier<List<PlaylistModel>> {
  static const _boxName = 'playlists';
  late Box<PlaylistModel> _box;
  static const _uuid = Uuid();

  PlaylistNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    _box = await Hive.openBox<PlaylistModel>(_boxName);
    state = _box.values.toList();
  }

  Future<void> _save() async {
    await _box.clear();
    for (final p in state) {
      await _box.put(p.id, p);
    }
  }

  Future<PlaylistModel> createPlaylist(String name) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final playlist = PlaylistModel(
      id: _uuid.v4(),
      name: name,
      songIds: [],
      createdAt: now,
      updatedAt: now,
    );
    state = [...state, playlist];
    await _save();
    return playlist;
  }

  Future<void> deletePlaylist(String id) async {
    state = state.where((p) => p.id != id).toList();
    await _box.delete(id);
  }

  Future<void> renamePlaylist(String id, String name) async {
    state = state.map((p) {
      if (p.id == id) {
        return PlaylistModel(
          id: p.id,
          name: name,
          songIds: p.songIds,
          createdAt: p.createdAt,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
      }
      return p;
    }).toList();
    await _save();
  }

  Future<void> addSongToPlaylist(String playlistId, int songId) async {
    state = state.map((p) {
      if (p.id == playlistId && !p.songIds.contains(songId)) {
        return PlaylistModel(
          id: p.id,
          name: p.name,
          songIds: [...p.songIds, songId],
          createdAt: p.createdAt,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
      }
      return p;
    }).toList();
    await _save();
  }

  Future<void> removeSongFromPlaylist(String playlistId, int songId) async {
    state = state.map((p) {
      if (p.id == playlistId) {
        return PlaylistModel(
          id: p.id,
          name: p.name,
          songIds: p.songIds.where((id) => id != songId).toList(),
          createdAt: p.createdAt,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
      }
      return p;
    }).toList();
    await _save();
  }

  Future<void> reorderPlaylistSongs(
      String playlistId, int oldIndex, int newIndex) async {
    state = state.map((p) {
      if (p.id == playlistId) {
        final ids = [...p.songIds];
        final item = ids.removeAt(oldIndex);
        ids.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, item);
        return PlaylistModel(
          id: p.id,
          name: p.name,
          songIds: ids,
          createdAt: p.createdAt,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
      }
      return p;
    }).toList();
    await _save();
  }

  PlaylistModel? findById(String id) {
    try {
      return state.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

final playlistProvider =
    StateNotifierProvider<PlaylistNotifier, List<PlaylistModel>>(
  (ref) => PlaylistNotifier(),
);
