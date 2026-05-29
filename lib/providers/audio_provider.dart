import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import '../models/song_model.dart';
import '../services/muzica_audio_handler.dart';

// Holds the singleton audio handler
final audioHandlerProvider = Provider<MuzicaAudioHandler>((ref) {
  throw UnimplementedError('Must be overridden in ProviderScope');
});

// Exposes the raw AudioPlayer for position/state streams
final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  return ref.watch(audioHandlerProvider).player;
});

// Current playback position stream
final positionStreamProvider = StreamProvider<Duration>((ref) {
  return ref.watch(audioPlayerProvider).positionStream;
});

// Buffered position stream
final bufferedPositionProvider = StreamProvider<Duration>((ref) {
  return ref.watch(audioPlayerProvider).bufferedPositionStream;
});

// Current duration stream
final durationStreamProvider = StreamProvider<Duration?>((ref) {
  return ref.watch(audioPlayerProvider).durationStream;
});

// Playing state stream
final playingStreamProvider = StreamProvider<bool>((ref) {
  return ref.watch(audioPlayerProvider).playingStream;
});

// Processing state
final processingStateProvider = StreamProvider<ProcessingState>((ref) {
  return ref.watch(audioPlayerProvider).processingStateStream;
});

// Combined position data
class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  const PositionData(this.position, this.bufferedPosition, this.duration);
}

final positionDataProvider = StreamProvider<PositionData>((ref) {
  final player = ref.watch(audioPlayerProvider);
  return Rx.combineLatest3(
    player.positionStream,
    player.bufferedPositionStream,
    player.durationStream.map((d) => d ?? Duration.zero),
    (p, b, d) => PositionData(p, b, d),
  );
});

// Queue state stream
final queueStateProvider = StreamProvider<QueueState>((ref) {
  return ref.watch(audioHandlerProvider).queueStateStream;
});

// Repeat mode stream
final repeatModeProvider = StreamProvider<RepeatMode>((ref) {
  return ref.watch(audioHandlerProvider).repeatModeStream;
});

// Shuffle mode stream
final shuffleModeProvider = StreamProvider<ShuffleMode>((ref) {
  return ref.watch(audioHandlerProvider).shuffleModeStream;
});

// Current song convenience provider
final currentSongProvider = Provider<SongModel?>((ref) {
  final queueState = ref.watch(queueStateProvider).valueOrNull;
  return queueState?.currentSong;
});


// Sleep timer
class SleepTimerNotifier extends StateNotifier<Duration?> {
  Timer? _timer;
  final MuzicaAudioHandler _handler;

  SleepTimerNotifier(this._handler) : super(null);

  void start(int minutes) {
    _timer?.cancel();
    final duration = Duration(minutes: minutes);
    state = duration;

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state == null || state!.inSeconds <= 0) {
        t.cancel();
        _handler.pause();
        state = null;
        return;
      }
      state = state! - const Duration(seconds: 1);
    });
  }

  void cancel() {
    _timer?.cancel();
    state = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final sleepTimerProvider =
    StateNotifierProvider<SleepTimerNotifier, Duration?>((ref) {
  return SleepTimerNotifier(ref.watch(audioHandlerProvider));
});
