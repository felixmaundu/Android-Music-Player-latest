import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marquee/marquee.dart';

import '../core/theme/app_theme.dart';
import '../providers/audio_provider.dart';
import '../providers/library_provider.dart';
import '../services/muzica_audio_handler.dart';
import '../widgets/rotating_disc.dart';
import 'queue_screen.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen>
    with TickerProviderStateMixin {
  Color _dominantColor = const Color(0xFF7C3AED);
  Color _secondaryColor = const Color(0xFF1A0533);
  int? _lastArtworkId;
  bool _isSeeking = false;
  double _seekValue = 0;
  double _dragX = 0;

  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Keep the gradient in sync with the selected accent color when no
    // artwork palette has been extracted yet.
    if (_lastArtworkId == null) {
      final primary = Theme.of(context).colorScheme.primary;
      _dominantColor = primary;
      _secondaryColor = Color.alphaBlend(Colors.black.withAlpha(180), primary);
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  Future<void> _extractColors(int songId) async {
    if (_lastArtworkId == songId) return;
    _lastArtworkId = songId;
    final primary = Theme.of(context).colorScheme.primary;
    setState(() {
      _dominantColor = primary;
      _secondaryColor = Color.alphaBlend(Colors.black.withAlpha(180), primary);
    });
  }

  @override
  Widget build(BuildContext context) {
    final queueSong = ref.watch(currentSongProvider);
    final libraryState = ref.watch(libraryProvider);
    final currentSong = queueSong != null
        ? (libraryState.songs.where((s) => s.id == queueSong.id).firstOrNull ?? queueSong)
        : null;
    final playingAsync = ref.watch(playingStreamProvider);
    final isPlaying = playingAsync.valueOrNull ?? false;
    final positionData = ref.watch(positionDataProvider).valueOrNull;
    final repeatMode = ref.watch(repeatModeProvider).valueOrNull ?? RepeatMode.off;
    final shuffleMode = ref.watch(shuffleModeProvider).valueOrNull ?? ShuffleMode.off;
    final handler = ref.read(audioHandlerProvider);

    if (currentSong != null) _extractColors(currentSong.id);

    final progress = positionData != null && positionData.duration.inMilliseconds > 0
        ? positionData.position.inMilliseconds / positionData.duration.inMilliseconds
        : 0.0;

    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GestureDetector(
        onHorizontalDragUpdate: (details) {
          setState(() => _dragX += details.delta.dx);
        },
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity < -300) {
            handler.skipToNext();
            _triggerBounce();
          } else if (velocity > 300) {
            handler.skipToPrevious();
            _triggerBounce();
          }
          setState(() => _dragX = 0);
        },
        onHorizontalDragCancel: () => setState(() => _dragX = 0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _dominantColor.withValues(alpha: 0.9),
                _secondaryColor,
                Colors.black,
              ],
              stops: const [0, 0.4, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildTopBar(context, handler),
                const SizedBox(height: 24),
                // Rotating disc with bounce + swipe drag feedback
                Transform.translate(
                  offset: Offset(_dragX * 0.35, 0),
                  child: Opacity(
                    opacity: (1.0 - _dragX.abs() / (screenWidth * 0.8)).clamp(0.4, 1.0),
                    child: ScaleTransition(
                      scale: _bounceAnimation,
                      child: RotatingDisc(
                        songId: currentSong?.id,
                        isPlaying: isPlaying,
                        size: screenWidth * 0.72,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                _buildSongInfo(context, currentSong, handler),
                const SizedBox(height: 24),
                _buildSeekBar(context, positionData, progress),
                const SizedBox(height: 20),
                _buildMainControls(context, handler, isPlaying),
                const SizedBox(height: 20),
                _buildSecondaryControls(context, handler, repeatMode, shuffleMode, currentSong),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, MuzicaAudioHandler handler) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: Colors.white, size: 32),
          ),
          const Spacer(),
          Text(
            'NOW PLAYING',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QueueScreen()),
            ),
            icon: const Icon(Icons.queue_music_rounded,
                color: Colors.white, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildSongInfo(BuildContext context, song, MuzicaAudioHandler handler) {
    final isFav = song?.isFavourite ?? false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                song != null && song.title.length > 22
                    ? SizedBox(
                        height: 28,
                        child: Marquee(
                          text: song.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Nunito',
                          ),
                          blankSpace: 60,
                          velocity: 35,
                          pauseAfterRound: const Duration(seconds: 2),
                          fadingEdgeStartFraction: 0.05,
                          fadingEdgeEndFraction: 0.05,
                        ),
                      )
                    : Text(
                        song?.title ?? 'Nothing Playing',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Nunito',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                const SizedBox(height: 4),
                Text(
                  song?.artist ?? '',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {
              if (song != null) {
                ref.read(libraryProvider.notifier).toggleFavourite(song.id);
                _triggerBounce();
              }
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(isFav),
                color: isFav ? Colors.red : Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeekBar(BuildContext context, positionData, double progress) {
    final pos = positionData?.position ?? Duration.zero;
    final dur = positionData?.duration ?? Duration.zero;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 3.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
              thumbColor: Colors.white,
              overlayColor: Colors.white.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: _isSeeking ? _seekValue : progress.clamp(0.0, 1.0),
              onChangeStart: (v) {
                _isSeeking = true;
                _seekValue = v;
              },
              onChanged: (v) => setState(() => _seekValue = v),
              onChangeEnd: (v) {
                _isSeeking = false;
                final target = Duration(
                  milliseconds: (v * dur.inMilliseconds).toInt(),
                );
                ref.read(audioHandlerProvider).seek(target);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(pos),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _formatDuration(dur),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainControls(
      BuildContext context, MuzicaAudioHandler handler, bool isPlaying) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Previous — long-press rewinds
        _SeekButton(
          icon: Icons.skip_previous_rounded,
          fastIcon: Icons.fast_rewind_rounded,
          size: 42,
          onTap: () {
            handler.skipToPrevious();
            _triggerBounce();
          },
          onSeekStep: () => handler.seek(
            handler.player.position - const Duration(seconds: 10),
          ),
        ),
        const SizedBox(width: 24),
        // Play/Pause
        GestureDetector(
          onTap: () {
            isPlaying ? handler.pause() : handler.play();
            _triggerBounce();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                key: ValueKey(isPlaying),
                color: Theme.of(context).colorScheme.primary,
                size: 40,
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        // Next — long-press fast-forwards
        _SeekButton(
          icon: Icons.skip_next_rounded,
          fastIcon: Icons.fast_forward_rounded,
          size: 42,
          onTap: () {
            handler.skipToNext();
            _triggerBounce();
          },
          onSeekStep: () => handler.seek(
            handler.player.position + const Duration(seconds: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondaryControls(
    BuildContext context,
    MuzicaAudioHandler handler,
    RepeatMode repeatMode,
    ShuffleMode shuffleMode,
    song,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SecondaryButton(
            icon: Icons.shuffle_rounded,
            isActive: shuffleMode == ShuffleMode.on,
            onTap: handler.toggleShuffleMode,
          ),
          _SecondaryButton(
            icon: Icons.equalizer_rounded,
            isActive: false,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _EqualizerShortcut()),
            ),
          ),
          _SpeedButton(onTap: () => _showSpeedSheet(context, handler)),
          _RepeatButton(repeatMode: repeatMode, onTap: handler.toggleRepeatMode),
        ],
      ),
    );
  }

  void _showSpeedSheet(BuildContext context, MuzicaAudioHandler handler) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SpeedSheet(handler: handler),
    );
  }

  void _triggerBounce() {
    _bounceController.forward().then((_) => _bounceController.reverse());
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours > 0 ? '${d.inHours}:' : '';
    return '$h$m:$s';
  }
}

// ─── Seek button (prev/next with long-press fast-seek) ───────────────────────

class _SeekButton extends StatefulWidget {
  final IconData icon;
  final IconData fastIcon;
  final double size;
  final VoidCallback onTap;
  final VoidCallback onSeekStep;

  const _SeekButton({
    required this.icon,
    required this.fastIcon,
    required this.size,
    required this.onTap,
    required this.onSeekStep,
  });

  @override
  State<_SeekButton> createState() => _SeekButtonState();
}

class _SeekButtonState extends State<_SeekButton> {
  Timer? _timer;
  bool _isFastSeeking = false;

  void _onLongPressStart(LongPressStartDetails _) {
    setState(() => _isFastSeeking = true);
    widget.onSeekStep();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      widget.onSeekStep();
    });
  }

  void _onLongPressEnd(LongPressEndDetails _) => _stop();
  void _onLongPressCancel() => _stop();

  void _stop() {
    _timer?.cancel();
    _timer = null;
    if (mounted) setState(() => _isFastSeeking = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onLongPressStart: _onLongPressStart,
      onLongPressEnd: _onLongPressEnd,
      onLongPressCancel: _onLongPressCancel,
      child: AnimatedScale(
        scale: _isFastSeeking ? 1.25 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: Icon(
            _isFastSeeking ? widget.fastIcon : widget.icon,
            key: ValueKey(_isFastSeeking),
            color: Colors.white,
            size: widget.size,
          ),
        ),
      ),
    );
  }
}

// ─── Secondary controls ───────────────────────────────────────────────────────

class _SecondaryButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _SecondaryButton(
      {required this.icon, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Icon(icon,
              color: isActive ? Colors.white : Colors.white60, size: 26),
          if (isActive)
            Container(
              width: 4,
              height: 4,
              margin: const EdgeInsets.only(top: 30),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }
}

class _RepeatButton extends StatelessWidget {
  final RepeatMode repeatMode;
  final VoidCallback onTap;

  const _RepeatButton({required this.repeatMode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (icon, isActive) = switch (repeatMode) {
      RepeatMode.one => (Icons.repeat_one_rounded, true),
      RepeatMode.all => (Icons.repeat_rounded, true),
      RepeatMode.off => (Icons.repeat_rounded, false),
    };
    return _SecondaryButton(icon: icon, isActive: isActive, onTap: onTap);
  }
}

class _SpeedButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SpeedButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: const Icon(Icons.speed_rounded, color: Colors.white60, size: 26),
    );
  }
}

// ─── Speed sheet ──────────────────────────────────────────────────────────────

class _SpeedSheet extends ConsumerStatefulWidget {
  final MuzicaAudioHandler handler;
  const _SpeedSheet({required this.handler});

  @override
  ConsumerState<_SpeedSheet> createState() => _SpeedSheetState();
}

class _SpeedSheetState extends ConsumerState<_SpeedSheet> {
  double _speed = 1.0;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Playback Speed',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),
            Text(
              '${_speed.toStringAsFixed(2)}x',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            Slider(
              value: _speed,
              min: 0.5,
              max: 2.0,
              divisions: 30,
              onChanged: (v) {
                setState(() => _speed = v);
                widget.handler.setPlaybackSpeed(v);
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((s) {
                return GestureDetector(
                  onTap: () {
                    setState(() => _speed = s);
                    widget.handler.setPlaybackSpeed(s);
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: _speed == s ? accent : AppColors.darkCardElevated,
                    ),
                    child: Text(
                      '${s}x',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _speed == s ? Colors.white : Colors.grey,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _EqualizerShortcut extends StatelessWidget {
  const _EqualizerShortcut();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Equalizer')),
      body: const Center(
          child: Text('Open Settings → Equalizer for full controls')),
    );
  }
}
