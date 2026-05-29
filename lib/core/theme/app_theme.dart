import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand (default violet – kept for backwards compat with hardcoded references)
  static const purple = Color(0xFF7C3AED);
  static const purpleLight = Color(0xFF9F67FF);
  static const purpleDark = Color(0xFF5B21B6);

  // Dark theme surfaces
  static const darkBg = Color(0xFF0A0A0A);
  static const darkSurface = Color(0xFF141414);
  static const darkCard = Color(0xFF1C1C1E);
  static const darkCardElevated = Color(0xFF242426);
  static const darkDivider = Color(0xFF2C2C2E);
  static const darkTextPrimary = Color(0xFFFFFFFF);
  static const darkTextSecondary = Color(0xFF8E8E93);
  static const darkTextTertiary = Color(0xFF48484A);

  // Light theme surfaces
  static const lightBg = Color(0xFFF2F2F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightCardElevated = Color(0xFFF2F2F7);
  static const lightDivider = Color(0xFFE5E5EA);
  static const lightTextPrimary = Color(0xFF000000);
  static const lightTextSecondary = Color(0xFF6C6C70);
  static const lightTextTertiary = Color(0xFFAEAEB2);

  // Mini player gradient
  static const miniPlayerGradientDark = [Color(0xFF2D1F6E), Color(0xFF1A0E3D)];
  static const miniPlayerGradientLight = [Color(0xFF7C3AED), Color(0xFF5B21B6)];
}

// ─── Color scheme presets ────────────────────────────────────────────────────

class MuzicaColorScheme {
  final String name;
  final Color primary;
  final Color secondary;
  final IconData icon;

  const MuzicaColorScheme({
    required this.name,
    required this.primary,
    required this.secondary,
    required this.icon,
  });
}

class AppColorSchemes {
  static const schemes = <MuzicaColorScheme>[
    MuzicaColorScheme(
      name: 'Violet',
      primary: Color(0xFF7C3AED),
      secondary: Color(0xFF9F67FF),
      icon: Icons.auto_awesome_rounded,
    ),
    MuzicaColorScheme(
      name: 'Ocean',
      primary: Color(0xFF2563EB),
      secondary: Color(0xFF60A5FA),
      icon: Icons.waves_rounded,
    ),
    MuzicaColorScheme(
      name: 'Emerald',
      primary: Color(0xFF059669),
      secondary: Color(0xFF34D399),
      icon: Icons.eco_rounded,
    ),
    MuzicaColorScheme(
      name: 'Sunset',
      primary: Color(0xFFEA580C),
      secondary: Color(0xFFFB923C),
      icon: Icons.wb_sunny_rounded,
    ),
    MuzicaColorScheme(
      name: 'Rose',
      primary: Color(0xFFE11D48),
      secondary: Color(0xFFFB7185),
      icon: Icons.favorite_rounded,
    ),
    MuzicaColorScheme(
      name: 'Amber',
      primary: Color(0xFFD97706),
      secondary: Color(0xFFFBBF24),
      icon: Icons.star_rounded,
    ),
    MuzicaColorScheme(
      name: 'Slate',
      primary: Color(0xFF475569),
      secondary: Color(0xFF94A3B8),
      icon: Icons.dark_mode_rounded,
    ),
    MuzicaColorScheme(
      name: 'Teal',
      primary: Color(0xFF0D9488),
      secondary: Color(0xFF2DD4BF),
      icon: Icons.water_drop_rounded,
    ),
  ];
}

// ─── Theme builders ──────────────────────────────────────────────────────────

class AppTheme {
  static ThemeData dark({Color? primary, Color? secondary}) {
    final p = primary ?? AppColors.purple;
    final s = secondary ?? AppColors.purpleLight;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: p,
        secondary: s,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.darkBg,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.darkBg,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: const TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.darkTextPrimary,
        unselectedLabelColor: AppColors.darkTextSecondary,
        labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: p, width: 2.5),
        ),
        dividerColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      listTileTheme: const ListTileThemeData(
        tileColor: Colors.transparent,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkDivider,
        thickness: 0.5,
        space: 0,
      ),
      iconTheme: const IconThemeData(color: AppColors.darkTextSecondary),
      sliderTheme: SliderThemeData(
        activeTrackColor: p,
        inactiveTrackColor: AppColors.darkDivider,
        thumbColor: Colors.white,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        trackHeight: 3,
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        overlayColor: p.withValues(alpha: 0.2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.darkTextSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? p : AppColors.darkCard,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? p : AppColors.darkTextSecondary,
        ),
      ),
      textTheme: _buildTextTheme(AppColors.darkTextPrimary, AppColors.darkTextSecondary),
      splashColor: p.withValues(alpha: 0.1),
      highlightColor: p.withValues(alpha: 0.05),
    );
  }

  static ThemeData light({Color? primary, Color? secondary}) {
    final p = primary ?? AppColors.purple;
    final s = secondary ?? AppColors.purpleLight;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: p,
        secondary: s,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightTextPrimary,
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.lightBg,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: AppColors.lightTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.lightBg,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: const TextStyle(
          color: AppColors.lightTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.lightTextPrimary,
        unselectedLabelColor: AppColors.lightTextSecondary,
        labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: p, width: 2.5),
        ),
        dividerColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      listTileTheme: const ListTileThemeData(
        tileColor: Colors.transparent,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightDivider,
        thickness: 0.5,
        space: 0,
      ),
      iconTheme: const IconThemeData(color: AppColors.lightTextSecondary),
      sliderTheme: SliderThemeData(
        activeTrackColor: p,
        inactiveTrackColor: AppColors.lightDivider,
        thumbColor: p,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        trackHeight: 3,
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        overlayColor: p.withValues(alpha: 0.2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? Colors.white : AppColors.lightTextSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? p : AppColors.lightDivider,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? p : AppColors.lightTextSecondary,
        ),
      ),
      textTheme: _buildTextTheme(AppColors.lightTextPrimary, AppColors.lightTextSecondary),
      splashColor: p.withValues(alpha: 0.1),
      highlightColor: p.withValues(alpha: 0.05),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    TextStyle n(Color color, double size, FontWeight weight) =>
        GoogleFonts.nunito(color: color, fontSize: size, fontWeight: weight);

    return TextTheme(
      displayLarge: n(primary, 32, FontWeight.w800),
      displayMedium: n(primary, 28, FontWeight.w700),
      displaySmall: n(primary, 24, FontWeight.w700),
      headlineLarge: n(primary, 22, FontWeight.w700),
      headlineMedium: n(primary, 20, FontWeight.w600),
      headlineSmall: n(primary, 18, FontWeight.w600),
      titleLarge: n(primary, 17, FontWeight.w600),
      titleMedium: n(primary, 15, FontWeight.w600),
      titleSmall: n(primary, 13, FontWeight.w600),
      bodyLarge: n(primary, 15, FontWeight.w400),
      bodyMedium: n(secondary, 13, FontWeight.w400),
      bodySmall: n(secondary, 11, FontWeight.w400),
      labelLarge: n(primary, 14, FontWeight.w600),
      labelMedium: n(secondary, 12, FontWeight.w500),
      labelSmall: n(secondary, 10, FontWeight.w500),
    );
  }

  static ThemeData applyFont(ThemeData base) =>
      base.copyWith(textTheme: GoogleFonts.nunitoTextTheme(base.textTheme));
}
