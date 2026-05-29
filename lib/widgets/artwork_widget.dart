import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart' hide SongModel;

import '../core/theme/app_theme.dart';

class ArtworkWidget extends StatelessWidget {
  final int id;
  final ArtworkType type;
  final double size;
  final double borderRadius;
  final BoxFit fit;

  const ArtworkWidget({
    super.key,
    required this.id,
    this.type = ArtworkType.AUDIO,
    required this.size,
    this.borderRadius = 8,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return QueryArtworkWidget(
      id: id,
      type: type,
      size: size.toInt(),
      artworkBorder: BorderRadius.circular(borderRadius),
      artworkFit: fit,
      artworkWidth: size,
      artworkHeight: size,
      keepOldArtwork: true,
      nullArtworkWidget: _DefaultArtwork(size: size, borderRadius: borderRadius),
    );
  }
}

class _DefaultArtwork extends StatelessWidget {
  final double size;
  final double borderRadius;

  const _DefaultArtwork({required this.size, required this.borderRadius});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF2C2C3E), const Color(0xFF1C1C2E)]
              : [const Color(0xFFE8E0F5), const Color(0xFFD0C4ED)],
        ),
      ),
      child: Icon(
        Icons.music_note_rounded,
        color: AppColors.purple.withValues(alpha: 0.7),
        size: size * 0.45,
      ),
    );
  }
}
