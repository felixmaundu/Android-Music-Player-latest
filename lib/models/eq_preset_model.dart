import 'package:hive/hive.dart';

part 'eq_preset_model.g.dart';

@HiveType(typeId: 2)
class EqPresetModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<double> bands; // 5 bands: 60Hz, 230Hz, 910Hz, 3.6kHz, 14kHz  (-15 to +15 dB)

  @HiveField(3)
  double bassBoost; // 0-100

  @HiveField(4)
  final bool isCustom;

  EqPresetModel({
    required this.id,
    required this.name,
    required this.bands,
    this.bassBoost = 0,
    this.isCustom = false,
  });

  static List<EqPresetModel> get defaults => [
        EqPresetModel(id: 'normal', name: 'Normal', bands: [0, 0, 0, 0, 0]),
        EqPresetModel(id: 'pop', name: 'Pop', bands: [3, 4, 2, 0, -1]),
        EqPresetModel(id: 'rock', name: 'Rock', bands: [5, 3, -2, 3, 5]),
        EqPresetModel(id: 'jazz', name: 'Jazz', bands: [4, 2, -2, 2, 4]),
        EqPresetModel(id: 'classical', name: 'Classical', bands: [4, 0, -2, 0, 4]),
        EqPresetModel(id: 'electronic', name: 'Electronic', bands: [6, 4, 0, 4, 6]),
        EqPresetModel(id: 'hiphop', name: 'Hip-Hop', bands: [6, 4, 1, -1, 2]),
        EqPresetModel(id: 'rnb', name: 'R&B', bands: [5, 4, -1, 3, 3]),
        EqPresetModel(id: 'acoustic', name: 'Acoustic', bands: [3, 2, 1, 1, 2]),
        EqPresetModel(
            id: 'custom', name: 'Custom', bands: [0, 0, 0, 0, 0], isCustom: true),
      ];

  static const bandLabels = ['60Hz', '230Hz', '910Hz', '3.6kHz', '14kHz'];
}
