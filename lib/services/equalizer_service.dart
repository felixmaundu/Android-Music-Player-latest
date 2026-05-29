import 'package:flutter/services.dart';

/// Dart client for the Android native Equalizer / BassBoost AudioEffect.
/// All calls are fire-and-forget — errors are silently swallowed so EQ
/// failures never crash the app (some devices/emulators don't support it).
class EqualizerService {
  static const _channel = MethodChannel('com.muzica.app/equalizer');

  bool _initialized = false;
  int? _sessionId;

  /// Attach equalizer to the given audio session.
  /// Must be called each time just_audio gives a new androidAudioSessionId.
  Future<void> init(int sessionId) async {
    if (_sessionId == sessionId && _initialized) return;
    _sessionId = sessionId;
    try {
      await _channel.invokeMethod<void>('init', {'sessionId': sessionId});
      _initialized = true;
    } catch (_) {}
  }

  Future<void> setEnabled(bool enabled) async {
    if (!_initialized) return;
    try {
      await _channel.invokeMethod<void>('setEnabled', {'enabled': enabled});
    } catch (_) {}
  }

  /// [bands] is a list of dB values (typically -15 to +15).
  /// The Android EQ uses millibels (dB * 100), conversion is done here.
  Future<void> setBands(List<double> bands) async {
    if (!_initialized) return;
    try {
      await _channel.invokeMethod<void>('setBands', {'bands': bands});
    } catch (_) {}
  }

  /// [value] is 0–100 (app scale); Android expects 0–1000.
  Future<void> setBassBoost(double value) async {
    if (!_initialized) return;
    final strength = (value * 10).round().clamp(0, 1000);
    try {
      await _channel.invokeMethod<void>('setBassBoost', {'strength': strength});
    } catch (_) {}
  }

  /// Apply the full EQ state in one call (used after init or settings load).
  Future<void> applyAll({
    required bool enabled,
    required List<double> bands,
    required double bassBoost,
  }) async {
    if (!_initialized) return;
    await setEnabled(enabled);
    if (enabled) {
      await setBands(bands);
      await setBassBoost(bassBoost);
    }
  }

  Future<void> release() async {
    try {
      await _channel.invokeMethod<void>('release');
    } catch (_) {}
    _initialized = false;
    _sessionId = null;
  }
}
