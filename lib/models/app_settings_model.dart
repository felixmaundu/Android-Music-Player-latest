import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'app_settings_model.g.dart';

@HiveType(typeId: 3)
class AppSettingsModel extends HiveObject {
  @HiveField(0)
  ThemeMode themeMode;

  @HiveField(1)
  bool crossfadeEnabled;

  @HiveField(2)
  double crossfadeDuration; // seconds (1–12)

  @HiveField(3)
  String eqPresetId;

  @HiveField(4)
  List<double> customEqBands;

  @HiveField(5)
  double customBassBoost;

  @HiveField(6)
  bool eqEnabled;

  @HiveField(7)
  bool gaplessPlayback;

  @HiveField(8)
  int? sleepTimerMinutes; // null = disabled

  @HiveField(9)
  double playbackSpeed; // 0.5 to 2.0

  @HiveField(10)
  bool showLyrics;

  @HiveField(11)
  bool keepScreenOn;

  @HiveField(12)
  int colorSchemeIndex; // index into AppColorSchemes.schemes

  AppSettingsModel({
    this.themeMode = ThemeMode.system,
    this.crossfadeEnabled = false,
    this.crossfadeDuration = 5.0,
    this.eqPresetId = 'normal',
    this.customEqBands = const [0, 0, 0, 0, 0],
    this.customBassBoost = 0,
    this.eqEnabled = false,
    this.gaplessPlayback = true,
    this.sleepTimerMinutes,
    this.playbackSpeed = 1.0,
    this.showLyrics = true,
    this.keepScreenOn = false,
    this.colorSchemeIndex = 0,
  });
}
