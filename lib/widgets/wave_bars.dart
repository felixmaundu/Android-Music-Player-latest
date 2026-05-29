import 'dart:math';
import 'package:flutter/material.dart';

class WaveBars extends StatefulWidget {
  final bool isPlaying;
  final Color color;
  final int barCount;
  final double width;
  final double height;

  const WaveBars({
    super.key,
    required this.isPlaying,
    this.color = Colors.white,
    this.barCount = 4,
    this.width = 20,
    this.height = 18,
  });

  @override
  State<WaveBars> createState() => _WaveBarsState();
}

class _WaveBarsState extends State<WaveBars> with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];
  final List<Animation<double>> _animations = [];
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    for (int i = 0; i < widget.barCount; i++) {
      final duration = Duration(milliseconds: 400 + _random.nextInt(400));
      final ctrl = AnimationController(vsync: this, duration: duration);
      final anim = Tween<double>(
        begin: 0.2,
        end: 1.0,
      ).animate(CurvedAnimation(parent: ctrl, curve: Curves.easeInOut));
      _controllers.add(ctrl);
      _animations.add(anim);
      if (widget.isPlaying) {
        Future.delayed(Duration(milliseconds: i * 80), () {
          if (mounted) ctrl.repeat(reverse: true);
        });
      }
    }
  }

  @override
  void didUpdateWidget(WaveBars old) {
    super.didUpdateWidget(old);
    if (old.isPlaying != widget.isPlaying) {
      if (widget.isPlaying) {
        for (int i = 0; i < _controllers.length; i++) {
          Future.delayed(Duration(milliseconds: i * 80), () {
            if (mounted) _controllers[i].repeat(reverse: true);
          });
        }
      } else {
        for (final c in _controllers) {
          c.animateTo(0.2, duration: const Duration(milliseconds: 300));
        }
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(widget.barCount, (i) {
          return AnimatedBuilder(
            animation: _animations[i],
            builder: (_, __) {
              return Container(
                width: (widget.width / widget.barCount) - 1.5,
                height: widget.height * _animations[i].value,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
