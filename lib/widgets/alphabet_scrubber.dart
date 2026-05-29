import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';

class AlphabetScrubber extends StatefulWidget {
  final void Function(String letter) onLetterSelected;
  final List<String> availableLetters;

  const AlphabetScrubber({
    super.key,
    required this.onLetterSelected,
    this.availableLetters = const [],
  });

  @override
  State<AlphabetScrubber> createState() => _AlphabetScrubberState();
}

class _AlphabetScrubberState extends State<AlphabetScrubber> {
  String? _hoveredLetter;
  final _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ#'.split('');

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (d) => _onDrag(d.localPosition, context),
      onVerticalDragEnd: (_) => setState(() => _hoveredLetter = null),
      onTapDown: (d) => _onDrag(d.localPosition, context),
      onTapUp: (_) => setState(() => _hoveredLetter = null),
      child: Container(
        width: 20,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _letters.map((letter) {
            final isActive = widget.availableLetters.isEmpty ||
                widget.availableLetters.contains(letter);
            final isHovered = _hoveredLetter == letter;
            return Expanded(
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: isHovered ? 11 : 9,
                    fontWeight:
                        isHovered ? FontWeight.w700 : FontWeight.w500,
                    color: isHovered
                        ? AppColors.purple
                        : isActive
                            ? Theme.of(context).textTheme.bodySmall?.color
                            : Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _onDrag(Offset localPosition, BuildContext context) {
    final height = context.size?.height ?? 0;
    if (height == 0) return;
    final index =
        ((localPosition.dy / height) * _letters.length).clamp(0, _letters.length - 1).toInt();
    final letter = _letters[index];
    if (_hoveredLetter != letter) {
      setState(() => _hoveredLetter = letter);
      HapticFeedback.selectionClick();
      widget.onLetterSelected(letter);
    }
  }
}
