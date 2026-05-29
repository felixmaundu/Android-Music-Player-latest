import 'package:hive/hive.dart';

part 'playlist_model.g.dart';

@HiveType(typeId: 1)
class PlaylistModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<int> songIds; // SongModel ids

  @HiveField(3)
  final int createdAt;

  @HiveField(4)
  int updatedAt;

  @HiveField(5)
  final bool isSmartPlaylist;

  @HiveField(6)
  final String? smartType; // 'recently_added', 'most_played', 'recently_played'

  PlaylistModel({
    required this.id,
    required this.name,
    this.songIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isSmartPlaylist = false,
    this.smartType,
  });

  int get trackCount => songIds.length;

  @override
  bool operator ==(Object other) => other is PlaylistModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
