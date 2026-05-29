import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import '../models/song_model.dart';

Future<MuzicaAudioHandler> initAudioService() async {
  return await AudioService.init(
    builder: () => MuzicaAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.muzica.app.audio',
      androidNotificationChannelName: 'Muzica',
      androidNotificationOngoing: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
      androidShowNotificationBadge: true,
    ),
  );
}

enum RepeatMode { off, one, all }

enum ShuffleMode { off, on }

class QueueState {
  final List<SongModel> queue;
  final int? currentIndex;

  const QueueState({required this.queue, this.currentIndex});

  SongModel? get currentSong =>
      currentIndex != null && currentIndex! < queue.length
          ? queue[currentIndex!]
          : null;

  bool get hasPrevious => currentIndex != null && currentIndex! > 0;
  bool get hasNext =>
      currentIndex != null && currentIndex! < queue.length - 1;
}

class MuzicaAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  // Crossfade support — two players
  final AudioPlayer _crossfadePlayer = AudioPlayer();
  bool _crossfading = false;
  Timer? _crossfadeTimer;
  double crossfadeDuration = 5.0;
  bool crossfadeEnabled = false;

  final BehaviorSubject<List<SongModel>> _queueSubject =
      BehaviorSubject.seeded([]);
  final BehaviorSubject<int?> _currentIndexSubject =
      BehaviorSubject.seeded(null);
  final BehaviorSubject<RepeatMode> _repeatModeSubject =
      BehaviorSubject.seeded(RepeatMode.off);
  final BehaviorSubject<ShuffleMode> _shuffleModeSubject =
      BehaviorSubject.seeded(ShuffleMode.off);

  List<int> _shuffledIndices = [];

  AudioPlayer get player => _player;

  Stream<QueueState> get queueStateStream => Rx.combineLatest2(
        _queueSubject,
        _currentIndexSubject,
        (queue, index) => QueueState(queue: queue, currentIndex: index),
      );

  Stream<RepeatMode> get repeatModeStream => _repeatModeSubject.stream;
  Stream<ShuffleMode> get shuffleModeStream => _shuffleModeSubject.stream;

  QueueState get queueState =>
      QueueState(queue: _queueSubject.value, currentIndex: _currentIndexSubject.value);

  RepeatMode get repeatMode => _repeatModeSubject.value;
  ShuffleMode get shuffleMode => _shuffleModeSubject.value;

  MuzicaAudioHandler() {
    _init();
  }

  void _init() {
    _player.playbackEventStream.listen(
      _broadcastState,
      onError: (Object e, StackTrace st) {},
    );

    _player.durationStream.listen((duration) {
      _updateMediaItemDuration(duration);
    });

    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _onTrackCompleted();
      }
    });

    _player.positionStream.listen((pos) {
      if (crossfadeEnabled &&
          !_crossfading &&
          _player.duration != null &&
          _player.duration!.inMilliseconds > 0) {
        final remaining = _player.duration! - pos;
        if (remaining.inSeconds <= crossfadeDuration &&
            queueState.hasNext) {
          _startCrossfade();
        }
      }
    });
  }

  Future<void> _startCrossfade() async {
    if (_crossfading) return;
    final nextIndex = _getNextIndex();
    if (nextIndex == null) return;

    final nextSong = _queueSubject.value[nextIndex];
    _crossfading = true;

    try {
      await _crossfadePlayer.setFilePath(nextSong.uri);
      await _crossfadePlayer.setVolume(0.0);
      await _crossfadePlayer.play();

      final steps = (crossfadeDuration * 20).toInt();
      int step = 0;
      _crossfadeTimer?.cancel();
      _crossfadeTimer = Timer.periodic(const Duration(milliseconds: 50), (t) {
        step++;
        final progress = step / steps;
        if (progress >= 1.0) {
          t.cancel();
          _player.stop();
          _crossfadePlayer.setVolume(1.0);
          _crossfading = false;
          _currentIndexSubject.add(nextIndex);
          _syncMainPlayerFromCrossfade(nextSong);
        } else {
          _player.setVolume(1.0 - progress);
          _crossfadePlayer.setVolume(progress);
        }
      });
    } catch (_) {
      _crossfading = false;
    }
  }

  Future<void> _syncMainPlayerFromCrossfade(SongModel song) async {
    final pos = _crossfadePlayer.position;
    await _player.setFilePath(song.uri);
    await _player.seek(pos);
    await _player.setVolume(1.0);
    await _player.play();
    await _crossfadePlayer.stop();
    _updateMediaItem(song);
  }

  void _onTrackCompleted() {
    if (_crossfading) return;
    switch (_repeatModeSubject.value) {
      case RepeatMode.one:
        _player.seek(Duration.zero);
        _player.play();
        break;
      case RepeatMode.all:
        skipToNext();
        break;
      case RepeatMode.off:
        if (queueState.hasNext) {
          skipToNext();
        }
        break;
    }
  }

  int? _getNextIndex() {
    final current = _currentIndexSubject.value;
    if (current == null) return null;
    final queue = _queueSubject.value;
    if (_shuffleModeSubject.value == ShuffleMode.on) {
      final currentPos = _shuffledIndices.indexOf(current);
      if (currentPos < _shuffledIndices.length - 1) {
        return _shuffledIndices[currentPos + 1];
      }
      return repeatMode == RepeatMode.all ? _shuffledIndices.first : null;
    }
    if (current < queue.length - 1) return current + 1;
    return repeatMode == RepeatMode.all ? 0 : null;
  }

  int? _getPreviousIndex() {
    final current = _currentIndexSubject.value;
    if (current == null) return null;
    final queue = _queueSubject.value;
    if (_shuffleModeSubject.value == ShuffleMode.on) {
      final currentPos = _shuffledIndices.indexOf(current);
      if (currentPos > 0) return _shuffledIndices[currentPos - 1];
      return repeatMode == RepeatMode.all ? _shuffledIndices.last : null;
    }
    if (current > 0) return current - 1;
    return repeatMode == RepeatMode.all ? queue.length - 1 : null;
  }

  Future<void> loadSongs(List<SongModel> songs, int startIndex) async {
    _queueSubject.add(songs);
    _currentIndexSubject.add(startIndex);
    if (_shuffleModeSubject.value == ShuffleMode.on) {
      _generateShuffledIndices(startIndex);
    }
    await _loadAndPlay(songs[startIndex]);
  }

  Future<void> _loadAndPlay(SongModel song) async {
    try {
      await _player.setFilePath(song.uri);
      await _player.setVolume(1.0);
      await _player.play();
      _updateMediaItem(song);
    } catch (e) {
      // Skip to next on error
      skipToNext();
    }
  }

  void _updateMediaItem(SongModel song) {
    mediaItem.add(MediaItem(
      id: song.id.toString(),
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: Duration(milliseconds: song.duration),
      artUri: song.artworkUri != null ? Uri.parse(song.artworkUri!) : null,
    ));
  }

  void _updateMediaItemDuration(Duration? duration) {
    final current = mediaItem.value;
    if (current != null && duration != null) {
      mediaItem.add(current.copyWith(duration: duration));
    }
  }

  void _generateShuffledIndices(int startIndex) {
    final length = _queueSubject.value.length;
    _shuffledIndices = List.generate(length, (i) => i)..remove(startIndex);
    _shuffledIndices.shuffle();
    _shuffledIndices.insert(0, startIndex);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    await _crossfadePlayer.stop();
    _crossfadeTimer?.cancel();
    _crossfading = false;
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async {
    final nextIndex = _getNextIndex();
    if (nextIndex != null) {
      _currentIndexSubject.add(nextIndex);
      await _loadAndPlay(_queueSubject.value[nextIndex]);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    // If more than 3 seconds in, restart; otherwise go previous
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    final prevIndex = _getPreviousIndex();
    if (prevIndex != null) {
      _currentIndexSubject.add(prevIndex);
      await _loadAndPlay(_queueSubject.value[prevIndex]);
    }
  }

  Future<void> skipToIndex(int index) async {
    if (index < 0 || index >= _queueSubject.value.length) return;
    _currentIndexSubject.add(index);
    await _loadAndPlay(_queueSubject.value[index]);
  }

  Future<void> addToQueue(SongModel song) async {
    final queue = [..._queueSubject.value, song];
    _queueSubject.add(queue);
  }

  Future<void> playNext(SongModel song) async {
    final currentIndex = _currentIndexSubject.value ?? 0;
    final queue = [..._queueSubject.value];
    queue.insert(currentIndex + 1, song);
    _queueSubject.add(queue);
  }

  Future<void> removeFromQueue(int index) async {
    final queue = [..._queueSubject.value];
    queue.removeAt(index);
    _queueSubject.add(queue);
    final currentIndex = _currentIndexSubject.value;
    if (currentIndex != null && index < currentIndex) {
      _currentIndexSubject.add(currentIndex - 1);
    }
  }

  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    final queue = [..._queueSubject.value];
    final item = queue.removeAt(oldIndex);
    final adjustedNew = newIndex > oldIndex ? newIndex - 1 : newIndex;
    queue.insert(adjustedNew, item);
    _queueSubject.add(queue);

    final currentIndex = _currentIndexSubject.value;
    if (currentIndex != null) {
      if (currentIndex == oldIndex) {
        _currentIndexSubject.add(adjustedNew);
      } else if (oldIndex < currentIndex && adjustedNew >= currentIndex) {
        _currentIndexSubject.add(currentIndex - 1);
      } else if (oldIndex > currentIndex && adjustedNew <= currentIndex) {
        _currentIndexSubject.add(currentIndex + 1);
      }
    }
  }

  void toggleRepeatMode() {
    final current = _repeatModeSubject.value;
    final next = RepeatMode.values[(current.index + 1) % RepeatMode.values.length];
    _repeatModeSubject.add(next);
  }

  void toggleShuffleMode() {
    final current = _shuffleModeSubject.value;
    if (current == ShuffleMode.off) {
      _shuffleModeSubject.add(ShuffleMode.on);
      _generateShuffledIndices(_currentIndexSubject.value ?? 0);
    } else {
      _shuffleModeSubject.add(ShuffleMode.off);
      _shuffledIndices = [];
    }
  }

  Future<void> setPlaybackSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> rewind() =>
      _player.seek(_player.position - const Duration(seconds: 10));

  @override
  Future<void> fastForward() =>
      _player.seek(_player.position + const Duration(seconds: 10));

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    final repeat = _repeatModeSubject.value;
    final shuffle = _shuffleModeSubject.value;

    playbackState.add(playbackState.value.copyWith(
      controls: [
        // 0 — Seek back 10s
        const MediaControl(
          androidIcon: 'drawable/ic_replay_10',
          label: '-10s',
          action: MediaAction.rewind,
        ),
        // 1 — Previous
        MediaControl.skipToPrevious,
        // 2 — Play/Pause
        if (playing) MediaControl.pause else MediaControl.play,
        // 3 — Next
        MediaControl.skipToNext,
        // 4 — Seek forward 10s
        const MediaControl(
          androidIcon: 'drawable/ic_forward_10',
          label: '+10s',
          action: MediaAction.fastForward,
        ),
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.rewind,
        MediaAction.fastForward,
        MediaAction.skipToPrevious,
        MediaAction.skipToNext,
      },
      androidCompactActionIndices: const [1, 2, 3], // Prev / Play-Pause / Next
      processingState: {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndexSubject.value,
      shuffleMode: _shuffleModeSubject.value == ShuffleMode.on
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
      repeatMode: {
        RepeatMode.off: AudioServiceRepeatMode.none,
        RepeatMode.one: AudioServiceRepeatMode.one,
        RepeatMode.all: AudioServiceRepeatMode.all,
      }[_repeatModeSubject.value]!,
    ));
  }

  Future<void> cleanup() async {
    _crossfadeTimer?.cancel();
    await _player.dispose();
    await _crossfadePlayer.dispose();
    _queueSubject.close();
    _currentIndexSubject.close();
    _repeatModeSubject.close();
    _shuffleModeSubject.close();
  }
}
