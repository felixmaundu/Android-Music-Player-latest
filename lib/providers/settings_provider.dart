import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/app_settings_model.dart';

class SettingsNotifier extends StateNotifier<AppSettingsModel> {
  static const _boxName = 'settings';
  late Box<AppSettingsModel> _box;

  SettingsNotifier() : super(AppSettingsModel()) {
    _load();
  }

  Future<void> _load() async {
    _box = await Hive.openBox<AppSettingsModel>(_boxName);
    final saved = _box.get('settings');
    if (saved != null) state = saved;
  }

  Future<void> _save() async {
    await _box.put('settings', state);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = _copyWith(themeMode: mode);
    await _save();
  }

  Future<void> setCrossfadeEnabled(bool enabled) async {
    state = _copyWith(crossfadeEnabled: enabled);
    await _save();
  }

  Future<void> setCrossfadeDuration(double seconds) async {
    state = _copyWith(crossfadeDuration: seconds);
    await _save();
  }

  Future<void> setEqPreset(String presetId) async {
    state = _copyWith(eqPresetId: presetId);
    await _save();
  }

  Future<void> setCustomEqBands(List<double> bands) async {
    state = _copyWith(customEqBands: bands);
    await _save();
  }

  Future<void> setCustomBassBoost(double boost) async {
    state = _copyWith(customBassBoost: boost);
    await _save();
  }

  Future<void> setEqEnabled(bool enabled) async {
    state = _copyWith(eqEnabled: enabled);
    await _save();
  }

  Future<void> setGaplessPlayback(bool enabled) async {
    state = _copyWith(gaplessPlayback: enabled);
    await _save();
  }

  Future<void> setSleepTimer(int? minutes) async {
    state = _copyWith(sleepTimerMinutes: minutes, clearSleepTimer: minutes == null);
    await _save();
  }

  Future<void> setPlaybackSpeed(double speed) async {
    state = _copyWith(playbackSpeed: speed);
    await _save();
  }

  Future<void> setKeepScreenOn(bool value) async {
    state = _copyWith(keepScreenOn: value);
    await _save();
  }

  Future<void> setColorScheme(int index) async {
    state = _copyWith(colorSchemeIndex: index);
    await _save();
  }

  AppSettingsModel _copyWith({
    ThemeMode? themeMode,
    bool? crossfadeEnabled,
    double? crossfadeDuration,
    String? eqPresetId,
    List<double>? customEqBands,
    double? customBassBoost,
    bool? eqEnabled,
    bool? gaplessPlayback,
    int? sleepTimerMinutes,
    bool clearSleepTimer = false,
    double? playbackSpeed,
    bool? showLyrics,
    bool? keepScreenOn,
    int? colorSchemeIndex,
  }) {
    return AppSettingsModel(
      themeMode: themeMode ?? state.themeMode,
      crossfadeEnabled: crossfadeEnabled ?? state.crossfadeEnabled,
      crossfadeDuration: crossfadeDuration ?? state.crossfadeDuration,
      eqPresetId: eqPresetId ?? state.eqPresetId,
      customEqBands: customEqBands ?? state.customEqBands,
      customBassBoost: customBassBoost ?? state.customBassBoost,
      eqEnabled: eqEnabled ?? state.eqEnabled,
      gaplessPlayback: gaplessPlayback ?? state.gaplessPlayback,
      sleepTimerMinutes: clearSleepTimer ? null : (sleepTimerMinutes ?? state.sleepTimerMinutes),
      playbackSpeed: playbackSpeed ?? state.playbackSpeed,
      showLyrics: showLyrics ?? state.showLyrics,
      keepScreenOn: keepScreenOn ?? state.keepScreenOn,
      colorSchemeIndex: colorSchemeIndex ?? state.colorSchemeIndex,
    );
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettingsModel>(
  (ref) => SettingsNotifier(),
);
