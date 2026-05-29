import 'dart:math';
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart' hide SongModel;


class RotatingDisc extends StatefulWidget {
  final int? songId;
  final bool isPlaying;
  final double size;

  const RotatingDisc({
    super.key,
    this.songId,
    required this.isPlaying,
    this.size = 280,
  });

  @override
  State<RotatingDisc> createState() => _RotatingDiscState();
}

class _RotatingDiscState extends State<RotatingDisc>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (widget.isPlaying) _rotationController.repeat();
  }

  @override
  void didUpdateWidget(RotatingDisc old) {
    super.didUpdateWidget(old);
    if (old.isPlaying != widget.isPlaying) {
      if (widget.isPlaying) {
        _rotationController.repeat();
      } else {
        _rotationController.stop();
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final accent = Theme.of(context).colorScheme.primary;
    return AnimatedBuilder(
      animation: _rotationController,
      builder: (_, child) {
        return Transform.rotate(
          angle: _rotationController.value * 2 * pi,
          child: child,
        );
      },
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer disc
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0xFF2A2A2A), Color(0xFF0A0A0A)],
                  stops: [0.5, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
            ),
            // Groove rings
            ...List.generate(6, (i) {
              final ratio = 0.5 + i * 0.07;
              return Container(
                width: size * ratio,
                height: size * ratio,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.04),
                    width: 1,
                  ),
                ),
              );
            }),
            // Album art in the center
            ClipOval(
              child: SizedBox(
                width: size * 0.45,
                height: size * 0.45,
                child: widget.songId != null
                    ? QueryArtworkWidget(
                        id: widget.songId!,
                        type: ArtworkType.AUDIO,
                        artworkBorder: BorderRadius.zero,
                        nullArtworkWidget: _defaultArtwork(size * 0.45, accent),
                        artworkFit: BoxFit.cover,
                      )
                    : _defaultArtwork(size * 0.45, accent),
              ),
            ),
            // Center hole
            Container(
              width: size * 0.06,
              height: size * 0.06,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultArtwork(double size, Color accent) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFF2C2C2E),
      child: Icon(
        Icons.music_note_rounded,
        color: accent,
        size: size * 0.4,
      ),
    );
  }
}
