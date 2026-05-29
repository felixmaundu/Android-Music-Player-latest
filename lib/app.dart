import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';

class MuzicaApp extends ConsumerWidget {
  const MuzicaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final idx = settings.colorSchemeIndex.clamp(0, AppColorSchemes.schemes.length - 1);
    final scheme = AppColorSchemes.schemes[idx];

    return MaterialApp(
      title: 'Muzica',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: AppTheme.applyFont(AppTheme.light(primary: scheme.primary, secondary: scheme.secondary)),
      darkTheme: AppTheme.applyFont(AppTheme.dark(primary: scheme.primary, secondary: scheme.secondary)),
      home: const HomeScreen(),
    );
  }
}
