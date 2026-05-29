import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../providers/audio_provider.dart';
import '../providers/settings_provider.dart';
import 'equalizer_screen.dart';
import 'video_converter_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final handler = ref.read(audioHandlerProvider);
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          // ── Appearance ──
          _SectionHeader('Appearance'),
          _ThemeTile(
            currentMode: settings.themeMode,
            onChanged: notifier.setThemeMode,
          ),
          _ColorSchemeTile(
            currentIndex: settings.colorSchemeIndex,
            onChanged: notifier.setColorScheme,
          ),

          // ── Playback ──
          _SectionHeader('Playback'),
          SwitchListTile(
            secondary: Icon(Icons.blur_on_rounded, color: accent),
            title: const Text('Crossfade'),
            subtitle: const Text('Smooth transition between songs'),
            value: settings.crossfadeEnabled,
            onChanged: (v) {
              notifier.setCrossfadeEnabled(v);
              handler.crossfadeEnabled = v;
            },
          ),
          if (settings.crossfadeEnabled)
            _CrossfadeSlider(
              value: settings.crossfadeDuration,
              onChanged: (v) {
                notifier.setCrossfadeDuration(v);
                handler.crossfadeDuration = v;
              },
            ),
          SwitchListTile(
            secondary: Icon(Icons.skip_next_rounded, color: accent),
            title: const Text('Gapless Playback'),
            subtitle: const Text('No silence between tracks'),
            value: settings.gaplessPlayback,
            onChanged: notifier.setGaplessPlayback,
          ),
          SwitchListTile(
            secondary: Icon(Icons.screen_lock_portrait_rounded, color: accent),
            title: const Text('Keep Screen On'),
            subtitle: const Text('Screen stays on while playing'),
            value: settings.keepScreenOn,
            onChanged: notifier.setKeepScreenOn,
          ),

          // ── Sound ──
          _SectionHeader('Sound'),
          ListTile(
            leading: Icon(Icons.equalizer_rounded, color: accent),
            title: const Text('Equalizer & Sound Themes'),
            subtitle: Text(
              settings.eqEnabled
                  ? 'ON · ${settings.eqPresetId.toUpperCase()}'
                  : 'OFF',
            ),
            trailing: const Icon(Icons.chevron_right_rounded, size: 20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EqualizerScreen()),
            ),
          ),

          // ── Timer ──
          _SectionHeader('Sleep Timer'),
          _SleepTimerTile(
            currentMinutes: settings.sleepTimerMinutes,
            onChanged: notifier.setSleepTimer,
          ),

          // ── Tools ──
          _SectionHeader('Tools'),
          ListTile(
            leading: Icon(Icons.video_file_rounded, color: accent),
            title: const Text('Video to Audio Converter'),
            subtitle: const Text('Extract audio from video files'),
            trailing: const Icon(Icons.chevron_right_rounded, size: 20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VideoConverterScreen()),
            ),
          ),

          // ── About ──
          _SectionHeader('About'),
          ListTile(
            leading: Icon(Icons.info_outline_rounded, color: accent),
            title: const Text('Muzica'),
            subtitle: const Text('Version 1.0.0 · Free forever'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

// ─── Theme tile ──────────────────────────────────────────────────────────────

class _ThemeTile extends StatelessWidget {
  final ThemeMode currentMode;
  final void Function(ThemeMode) onChanged;

  const _ThemeTile({required this.currentMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: Icon(Icons.brightness_6_rounded, color: accent),
      title: const Text('Theme'),
      subtitle: Text(_modeLabel(currentMode)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkCard
            : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              const Text('Theme',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...ThemeMode.values.map((m) => RadioListTile<ThemeMode>(
                    title: Text(_modeLabel(m)),
                    subtitle: Text(_modeDesc(m)),
                    value: m,
                    groupValue: currentMode,
                    activeColor: accent,
                    onChanged: (v) {
                      if (v != null) onChanged(v);
                      Navigator.pop(context);
                    },
                  )),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  String _modeLabel(ThemeMode m) => switch (m) {
        ThemeMode.system => 'System Default',
        ThemeMode.dark => 'Dark Mode',
        ThemeMode.light => 'Light Mode',
      };

  String _modeDesc(ThemeMode m) => switch (m) {
        ThemeMode.system => 'Follows your system setting',
        ThemeMode.dark => 'Always use dark theme',
        ThemeMode.light => 'Always use light theme',
      };
}

// ─── Color scheme tile ───────────────────────────────────────────────────────

class _ColorSchemeTile extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onChanged;

  const _ColorSchemeTile({required this.currentIndex, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final idx = currentIndex.clamp(0, AppColorSchemes.schemes.length - 1);
    final scheme = AppColorSchemes.schemes[idx];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.primary,
        radius: 14,
        child: Icon(scheme.icon, color: Colors.white, size: 16),
      ),
      title: const Text('Accent Color'),
      subtitle: Text(scheme.name),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => _ColorSchemeSheet(
          currentIndex: idx,
          onChanged: (i) {
            onChanged(i);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}

class _ColorSchemeSheet extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onChanged;

  const _ColorSchemeSheet({
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final schemes = AppColorSchemes.schemes;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Accent Color',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose a colour theme for the app',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 16,
                crossAxisSpacing: 8,
                childAspectRatio: 0.85,
              ),
              itemCount: schemes.length,
              itemBuilder: (context, i) {
                final s = schemes[i];
                final isSelected = i == currentIndex;
                return GestureDetector(
                  onTap: () => onChanged(i),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: s.primary,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: s.primary.withValues(alpha: 0.5),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  )
                                ]
                              : null,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 3)
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 24)
                            : Icon(s.icon, color: Colors.white70, size: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.name,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected ? s.primary : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─── Crossfade slider ────────────────────────────────────────────────────────

class _CrossfadeSlider extends StatelessWidget {
  final double value;
  final void Function(double) onChanged;

  const _CrossfadeSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timer_rounded, size: 16, color: accent),
              const SizedBox(width: 8),
              Text(
                'Crossfade Duration: ${value.toStringAsFixed(1)}s',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: value,
              min: 1,
              max: 12,
              divisions: 22,
              label: '${value.toStringAsFixed(1)}s',
              onChanged: onChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1s', style: Theme.of(context).textTheme.bodySmall),
              Text('12s', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Sleep timer tile ────────────────────────────────────────────────────────

class _SleepTimerTile extends StatelessWidget {
  final int? currentMinutes;
  final void Function(int?) onChanged;

  const _SleepTimerTile(
      {required this.currentMinutes, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final timerOptions = [null, 15, 30, 45, 60, 90, 120];
    final accent = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Icon(Icons.nightlight_round_rounded, color: accent),
      title: const Text('Sleep Timer'),
      subtitle: Text(currentMinutes != null
          ? '${currentMinutes}min · Tap to change'
          : 'Off'),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              const Text('Sleep Timer',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...timerOptions.map((t) => RadioListTile<int?>(
                    title: Text(t == null ? 'Off' : '${t}min'),
                    value: t,
                    groupValue: currentMinutes,
                    activeColor: accent,
                    onChanged: (v) {
                      onChanged(v);
                      Navigator.pop(context);
                    },
                  )),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
