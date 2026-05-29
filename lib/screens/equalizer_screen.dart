import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../models/eq_preset_model.dart';
import '../providers/equalizer_provider.dart';
import '../providers/settings_provider.dart';

class EqualizerScreen extends ConsumerStatefulWidget {
  const EqualizerScreen({super.key});

  @override
  ConsumerState<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends ConsumerState<EqualizerScreen> {
  List<double> _bands = [0, 0, 0, 0, 0];
  double _bassBoost = 0;
  String _selectedPreset = 'normal';

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _selectedPreset = settings.eqPresetId;
    _bands = List<double>.from(settings.customEqBands);
    _bassBoost = settings.customBassBoost;
    _loadPreset(_selectedPreset, apply: false);
  }

  void _loadPreset(String id, {bool apply = true}) {
    final preset = EqPresetModel.defaults
        .firstWhere((p) => p.id == id, orElse: () => EqPresetModel.defaults.first);
    setState(() {
      _selectedPreset = id;
      if (!preset.isCustom) _bands = List<double>.from(preset.bands);
    });
    if (apply) {
      final notifier = ref.read(settingsProvider.notifier);
      notifier.setEqPreset(id);
      if (!preset.isCustom) {
        notifier.setCustomEqBands(preset.bands);
        _applyBands(preset.bands);
      }
    }
  }

  void _applyBands(List<double> bands) {
    final settings = ref.read(settingsProvider);
    if (!settings.eqEnabled) return;
    ref.read(equalizerServiceProvider).setBands(bands);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final eqService = ref.read(equalizerServiceProvider);
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Equalizer'),
        actions: [
          Switch(
            value: settings.eqEnabled,
            onChanged: (v) {
              notifier.setEqEnabled(v);
              eqService.setEnabled(v);
              if (v) {
                eqService.setBands(_bands);
                eqService.setBassBoost(_bassBoost);
              }
            },
            activeColor: accent,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Preset chips
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: EqPresetModel.defaults.length,
              itemBuilder: (_, i) {
                final preset = EqPresetModel.defaults[i];
                final isSelected = _selectedPreset == preset.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _loadPreset(preset.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: isSelected
                            ? accent
                            : Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkCard
                                : AppColors.lightCard,
                        border: Border.all(
                          color: isSelected ? accent : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        preset.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                children: [
                  // EQ band sliders
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: List.generate(5, (i) {
                        return _BandSlider(
                          label: EqPresetModel.bandLabels[i],
                          value: _bands[i],
                          onChanged: (v) {
                            setState(() {
                              _bands[i] = v;
                              _selectedPreset = 'custom';
                            });
                            final updated = List<double>.from(_bands);
                            notifier.setCustomEqBands(updated);
                            notifier.setEqPreset('custom');
                            if (settings.eqEnabled) {
                              eqService.setBands(updated);
                            }
                          },
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Bass boost
                  _BassBoostSlider(
                    value: _bassBoost,
                    onChanged: (v) {
                      setState(() => _bassBoost = v);
                      notifier.setCustomBassBoost(v);
                      if (settings.eqEnabled) {
                        eqService.setBassBoost(v);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BandSlider extends StatelessWidget {
  final String label;
  final double value;
  final void Function(double) onChanged;

  const _BandSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        Text(
          '${value > 0 ? '+' : ''}${value.toStringAsFixed(0)} dB',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: value != 0 ? accent : Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                activeTrackColor: accent,
                inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: value,
                min: -15,
                max: 15,
                divisions: 30,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.darkTextSecondary,
          ),
        ),
      ],
    );
  }
}

class _BassBoostSlider extends StatelessWidget {
  final double value;
  final void Function(double) onChanged;

  const _BassBoostSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.speaker_rounded, color: accent, size: 16),
            const SizedBox(width: 8),
            Text(
              'Bass Boost: ${value.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          child: Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 20,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
