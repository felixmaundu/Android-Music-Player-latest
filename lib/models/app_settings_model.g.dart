// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsModelAdapter extends TypeAdapter<AppSettingsModel> {
  @override
  final int typeId = 3;

  @override
  AppSettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettingsModel(
      themeMode: ThemeMode.values[fields[0] as int? ?? 0],
      crossfadeEnabled: fields[1] as bool? ?? false,
      crossfadeDuration: fields[2] as double? ?? 5.0,
      eqPresetId: fields[3] as String? ?? 'normal',
      customEqBands: (fields[4] as List?)?.cast<double>() ?? [0, 0, 0, 0, 0],
      customBassBoost: fields[5] as double? ?? 0,
      eqEnabled: fields[6] as bool? ?? false,
      gaplessPlayback: fields[7] as bool? ?? true,
      sleepTimerMinutes: fields[8] as int?,
      playbackSpeed: fields[9] as double? ?? 1.0,
      showLyrics: fields[10] as bool? ?? true,
      keepScreenOn: fields[11] as bool? ?? false,
      colorSchemeIndex: fields[12] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettingsModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.themeMode.index)
      ..writeByte(1)
      ..write(obj.crossfadeEnabled)
      ..writeByte(2)
      ..write(obj.crossfadeDuration)
      ..writeByte(3)
      ..write(obj.eqPresetId)
      ..writeByte(4)
      ..write(obj.customEqBands)
      ..writeByte(5)
      ..write(obj.customBassBoost)
      ..writeByte(6)
      ..write(obj.eqEnabled)
      ..writeByte(7)
      ..write(obj.gaplessPlayback)
      ..writeByte(8)
      ..write(obj.sleepTimerMinutes)
      ..writeByte(9)
      ..write(obj.playbackSpeed)
      ..writeByte(10)
      ..write(obj.showLyrics)
      ..writeByte(11)
      ..write(obj.keepScreenOn)
      ..writeByte(12)
      ..write(obj.colorSchemeIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
