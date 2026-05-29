import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../core/theme/app_theme.dart';
import '../models/song_model.dart';
import '../models/video_model.dart';
import '../providers/audio_provider.dart';
import 'video_converter_screen.dart';

class VideoPlayerScreen extends ConsumerStatefulWidget {
  final VideoModel video;

  const VideoPlayerScreen({super.key, required this.video});

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _showControls = true;
  bool _isFullScreen = false;
  bool _isMuted = false;
  bool _isPlayingInBackground = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      _controller = VideoPlayerController.file(File(widget.video.uri));
      await _controller!.initialize();
      _controller!.addListener(() => setState(() {}));
      setState(() => _isInitialized = true);
      _controller!.play();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot play video: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggleFullScreen() {
    setState(() => _isFullScreen = !_isFullScreen);
    if (_isFullScreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  /// Switch to background audio mode: pause video, hand URI to audio handler
  Future<void> _playAudioInBackground() async {
    _controller?.pause();
    setState(() => _isPlayingInBackground = true);

    // Build a SongModel from the video so the audio engine can play it
    final videoAsSong = SongModel(
      id: widget.video.id,
      title: widget.video.title,
      artist: widget.video.artist ?? 'Video',
      album: widget.video.album ?? 'Videos',
      uri: widget.video.uri,
      duration: widget.video.duration,
    );

    final handler = ref.read(audioHandlerProvider);
    await handler.loadSongs([videoAsSong], 0);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.headphones_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '"${widget.video.title}" playing as audio',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Stop',
          onPressed: () {
            ref.read(audioHandlerProvider).stop();
            setState(() => _isPlayingInBackground = false);
          },
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours > 0 ? '${d.inHours}:' : '';
    return '$h$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            if (!_isFullScreen) _buildTopBar(),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showControls = !_showControls),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isInitialized && _controller != null)
                      Center(
                        child: AspectRatio(
                          aspectRatio: _controller!.value.aspectRatio,
                          child: VideoPlayer(_controller!),
                        ),
                      )
                    else
                      const CircularProgressIndicator(color: AppColors.purple),
                    if (_showControls && _isInitialized) _buildControls(),
                  ],
                ),
              ),
            ),
            if (!_isFullScreen && _isInitialized && _controller != null)
              _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              widget.video.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Play audio in background
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                _isPlayingInBackground
                    ? Icons.headphones_rounded
                    : Icons.headset_rounded,
                key: ValueKey(_isPlayingInBackground),
                color: _isPlayingInBackground
                    ? AppColors.purple
                    : Colors.white,
                size: 22,
              ),
            ),
            tooltip: 'Play audio in background',
            onPressed: _playAudioInBackground,
          ),
          // Convert to audio
          IconButton(
            icon: const Icon(Icons.audio_file_rounded, color: Colors.white),
            tooltip: 'Extract Audio',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    VideoConverterScreen(preloadVideo: widget.video),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    final isPlaying = _controller?.value.isPlaying ?? false;
    return Container(
      color: Colors.black38,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            iconSize: 36,
            icon: const Icon(Icons.replay_10_rounded, color: Colors.white),
            onPressed: () => _controller!.seekTo(
                _controller!.value.position - const Duration(seconds: 10)),
          ),
          const SizedBox(width: 24),
          GestureDetector(
            onTap: () {
              isPlaying ? _controller!.pause() : _controller!.play();
              setState(() {});
            },
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.purple,
              ),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const SizedBox(width: 24),
          IconButton(
            iconSize: 36,
            icon: const Icon(Icons.forward_10_rounded, color: Colors.white),
            onPressed: () => _controller!.seekTo(
                _controller!.value.position + const Duration(seconds: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final position = _controller!.value.position;
    final duration = _controller!.value.duration;
    final progress = duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              activeTrackColor: AppColors.purple,
              inactiveTrackColor: Colors.grey.withValues(alpha: 0.4),
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: (v) {
                final target = Duration(
                    milliseconds: (v * duration.inMilliseconds).toInt());
                _controller!.seekTo(target);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Text(_formatDuration(position),
                    style: const TextStyle(color: Colors.white70, fontSize: 11)),
                const Spacer(),
                // Background audio toggle
                GestureDetector(
                  onTap: _playAudioInBackground,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.headphones_rounded,
                          color: _isPlayingInBackground
                              ? AppColors.purple
                              : Colors.white70,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Audio BG',
                          style: TextStyle(
                            fontSize: 10,
                            color: _isPlayingInBackground
                                ? AppColors.purple
                                : Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _isMuted = !_isMuted);
                    _controller!.setVolume(_isMuted ? 0 : 1.0);
                  },
                ),
                IconButton(
                  icon: Icon(
                    _isFullScreen
                        ? Icons.fullscreen_exit_rounded
                        : Icons.fullscreen_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: _toggleFullScreen,
                ),
                Text(_formatDuration(duration),
                    style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
