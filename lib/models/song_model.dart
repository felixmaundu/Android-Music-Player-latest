import 'package:hive/hive.dart';

part 'song_model.g.dart';

@HiveType(typeId: 0)
class SongModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String artist;

  @HiveField(3)
  final String album;

  @HiveField(4)
  final String? albumId;

  @HiveField(5)
  final String uri;

  @HiveField(6)
  final int duration; // milliseconds

  @HiveField(7)
  final int? size; // bytes

  @HiveField(8)
  final String? artworkUri;

  @HiveField(9)
  final int? trackNumber;

  @HiveField(10)
  final int? year;

  @HiveField(11)
  final String? genre;

  @HiveField(12)
  final String? dateAdded;

  @HiveField(13)
  bool isFavourite;

  @HiveField(14)
  int playCount;

  @HiveField(15)
  int? lastPlayedAt;

  SongModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.albumId,
    required this.uri,
    required this.duration,
    this.size,
    this.artworkUri,
    this.trackNumber,
    this.year,
    this.genre,
    this.dateAdded,
    this.isFavourite = false,
    this.playCount = 0,
    this.lastPlayedAt,
  });

  String get durationFormatted {
    final d = Duration(milliseconds: duration);
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = d.inHours > 0 ? '${d.inHours}:' : '';
    return '$hours$minutes:$seconds';
  }

  SongModel copyWith({bool? isFavourite, int? playCount, int? lastPlayedAt}) {
    return SongModel(
      id: id,
      title: title,
      artist: artist,
      album: album,
      albumId: albumId,
      uri: uri,
      duration: duration,
      size: size,
      artworkUri: artworkUri,
      trackNumber: trackNumber,
      year: year,
      genre: genre,
      dateAdded: dateAdded,
      isFavourite: isFavourite ?? this.isFavourite,
      playCount: playCount ?? this.playCount,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }

  @override
  bool operator ==(Object other) => other is SongModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
