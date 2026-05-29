class VideoModel {
  final int id;
  final String title;
  final String uri;
  final int duration; // milliseconds
  final int? size;
  final String? thumbnailUri;
  final String? artist;
  final String? album;
  final int? width;
  final int? height;
  final String? dateAdded;

  const VideoModel({
    required this.id,
    required this.title,
    required this.uri,
    required this.duration,
    this.size,
    this.thumbnailUri,
    this.artist,
    this.album,
    this.width,
    this.height,
    this.dateAdded,
  });

  String get durationFormatted {
    final d = Duration(milliseconds: duration);
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = d.inHours > 0 ? '${d.inHours}:' : '';
    return '$hours$minutes:$seconds';
  }

  String get sizeFormatted {
    if (size == null) return '';
    final mb = size! / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get resolution {
    if (width == null || height == null) return '';
    return '${width}x$height';
  }

  @override
  bool operator ==(Object other) => other is VideoModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
