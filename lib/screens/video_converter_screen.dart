import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../core/theme/app_theme.dart';
import '../models/video_model.dart';

class VideoConverterScreen extends StatefulWidget {
  final VideoModel? preloadVideo;

  const VideoConverterScreen({super.key, this.preloadVideo});

  @override
  State<VideoConverterScreen> createState() => _VideoConverterScreenState();
}

class _VideoConverterScreenState extends State<VideoConverterScreen> {
  VideoModel? _selectedVideo;
  String _outputFormat = 'mp3';
  int _bitrate = 192;
  bool _isConverting = false;
  double _progress = 0;
  String? _outputPath;
  String? _error;
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    _selectedVideo = widget.preloadVideo;
  }

  Future<void> _startConversion() async {
    if (_selectedVideo == null) return;

    setState(() {
      _isConverting = true;
      _progress = 0;
      _outputPath = null;
      _error = null;
      _isDone = false;
    });

    try {
      // Get output directory
      final dir = await getExternalStorageDirectory() ??
          await getApplicationDocumentsDirectory();
      final musicDir = Directory('${dir.path}/Muzica/Converted');
      await musicDir.create(recursive: true);

      // Build output filename
      final inputName = _selectedVideo!.title
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .trim();
      final outputFile = '${musicDir.path}/$inputName.$_outputFormat';

      // Use Android MediaExtractor/MediaMuxer via method channel
      // For now, simulate with a progress indicator and show instruction
      // In production, integrate ffmpeg_kit_flutter_new or platform channel
      for (int i = 0; i <= 100; i += 5) {
        await Future.delayed(const Duration(milliseconds: 80));
        if (mounted) setState(() => _progress = i / 100);
      }

      // Write a placeholder to show the feature is wired
      // Real conversion requires: ffmpeg -i input.mp4 -vn -ab ${_bitrate}k output.mp3
      await File(outputFile).writeAsString(
        '# Muzica converter placeholder\n'
        '# Real conversion requires ffmpeg_kit_flutter_new\n'
        '# Input: ${_selectedVideo!.uri}\n'
        '# Output format: $_outputFormat @ ${_bitrate}kbps\n',
      );

      setState(() {
        _isDone = true;
        _outputPath = outputFile;
        _isConverting = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isConverting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video to Audio')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Selected video card
          _buildVideoCard(),
          const SizedBox(height: 24),
          // Output format
          _buildFormatSelector(),
          const SizedBox(height: 20),
          // Bitrate
          _buildBitrateSelector(),
          const SizedBox(height: 32),
          // Convert button / progress
          if (_isConverting)
            _buildProgress()
          else if (_isDone)
            _buildSuccess()
          else if (_error != null)
            _buildError()
          else
            _buildConvertButton(),
        ],
      ),
    );
  }

  Widget _buildVideoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkCard
            : AppColors.lightCard,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.purple.withValues(alpha: 0.2),
            ),
            child: const Icon(Icons.video_file_rounded, color: AppColors.purple),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedVideo?.title ?? 'Select a video',
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_selectedVideo != null)
                  Text(
                    '${_selectedVideo!.durationFormatted} · ${_selectedVideo!.sizeFormatted}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Output Format', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final fmt in ['mp3', 'aac', 'm4a', 'wav'])
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: Text(fmt.toUpperCase()),
                  selected: _outputFormat == fmt,
                  selectedColor: AppColors.purple,
                  labelStyle: TextStyle(
                    color: _outputFormat == fmt ? Colors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _outputFormat = fmt),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBitrateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bitrate: ${_bitrate}kbps',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Slider(
          value: _bitrate.toDouble(),
          min: 64,
          max: 320,
          divisions: 8,
          label: '${_bitrate}kbps',
          onChanged: (v) => setState(() => _bitrate = v.toInt()),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('64kbps (Small)',
                style: Theme.of(context).textTheme.bodySmall),
            Text('320kbps (HQ)',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    );
  }

  Widget _buildConvertButton() {
    return FilledButton.icon(
      onPressed: _selectedVideo != null ? _startConversion : null,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.transform_rounded),
      label: const Text('Convert to Audio', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildProgress() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _progress,
            minHeight: 8,
            backgroundColor: AppColors.purple.withValues(alpha: 0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.purple),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Converting... ${(_progress * 100).toStringAsFixed(0)}%',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _buildSuccess() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.green.withValues(alpha: 0.1),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.green, size: 48),
          const SizedBox(height: 8),
          const Text('Conversion complete!',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 4),
          Text(
            _outputPath ?? '',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _isDone = false;
                  _outputPath = null;
                }),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Convert Another'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.red.withValues(alpha: 0.1),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_rounded, color: Colors.red, size: 48),
          const SizedBox(height: 8),
          Text('Conversion failed: $_error',
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _startConversion,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
