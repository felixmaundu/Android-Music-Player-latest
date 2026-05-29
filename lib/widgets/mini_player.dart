import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marquee/marquee.dart';

import '../providers/audio_provider.dart';
import '../screens/now_playing_screen.dart';
import 'artwork_widget.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    if (currentSong == null) return const SizedBox.shrink();

    final playingAsync = ref.watch(playingStreamProvider);
    final isPlaying = playingAsync.valueOrNull ?? false;
    final positionAsync = ref.watch(positionDataProvider);
    final positionData = positionAsync.valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    final progress = positionData != null && positionData.duration.inMilliseconds > 0
        ? positionData.position.inMilliseconds / positionData.duration.inMilliseconds
        : 0.0;

    // Derive gradient from the live accent color
    final gradientColors = isDark
        ? [
            Color.alphaBlend(Colors.black.withAlpha(100), primary),
            Color.alphaBlend(Colors.black.withAlpha(195), primary),
          ]
        : [
            primary,
            Color.alphaBlend(Colors.black.withAlpha(55), primary),
          ];

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => const NowPlayingScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            );
          },
        ),
      ),
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < -300) {
            ref.read(audioHandlerProvider).skipToNext();
          } else if (details.primaryVelocity! > 300) {
            ref.read(audioHandlerProvider).skipToPrevious();
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        height: 68,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Progress bar at top
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 2.5,
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
              child: Row(
                children: [
                  // Artwork
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ArtworkWidget(
                      id: currentSong.id,
                      size: 46,
                      borderRadius: 10,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Song info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildMarqueeTitle(currentSong.title),
                        const SizedBox(height: 2),
                        Text(
                          currentSong.artist,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Controls
                  _ControlButton(
                    icon: Icons.skip_previous_rounded,
                    onTap: () => ref.read(audioHandlerProvider).skipToPrevious(),
                  ),
                  const SizedBox(width: 4),
                  _PlayPauseButton(
                    isPlaying: isPlaying,
                    accentColor: primary,
                    onTap: () => isPlaying
                        ? ref.read(audioHandlerProvider).pause()
                        : ref.read(audioHandlerProvider).play(),
                  ),
                  const SizedBox(width: 4),
                  _ControlButton(
                    icon: Icons.skip_next_rounded,
                    onTap: () => ref.read(audioHandlerProvider).skipToNext(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarqueeTitle(String title) {
    if (title.length > 22) {
      return SizedBox(
        height: 18,
        child: Marquee(
          text: title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          scrollAxis: Axis.horizontal,
          blankSpace: 40,
          velocity: 30,
          pauseAfterRound: const Duration(seconds: 2),
          fadingEdgeStartFraction: 0.05,
          fadingEdgeEndFraction: 0.05,
        ),
      );
    }
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ControlButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.15),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final Color accentColor;
  final VoidCallback onTap;

  const _PlayPauseButton({
    required this.isPlaying,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            key: ValueKey(isPlaying),
            color: accentColor,
            size: 22,
          ),
        ),
      ),
    );
  }
}
