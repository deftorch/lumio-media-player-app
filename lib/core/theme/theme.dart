import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'colors.dart';
import 'typography.dart';

// ═══════════════════════════════════════════════════════════════
// LUMIO THEME
// ═══════════════════════════════════════════════════════════════

class LumioTheme {
  LumioTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: LumioColors.bgDeep,
      colorScheme: const ColorScheme.dark(
        surface: LumioColors.bgMid,
        primary: LumioColors.brandCyan,
        secondary: LumioColors.synthwaveAccent,
        onPrimary: LumioColors.bgDeep,
        onSurface: LumioColors.textPrimary,
        outline: Color(0x0FFFFFFF),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: LumioTypography.pageHeading(),
        iconTheme: const IconThemeData(color: LumioColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: LumioColors.brandCyan,
        unselectedItemColor: LumioColors.textTertiary,
        elevation: 0,
      ),
      textTheme: TextTheme(
        displayLarge:   LumioTypography.orbitron(fontSize: 26),
        displayMedium:  LumioTypography.orbitron(fontSize: 22),
        titleLarge:     LumioTypography.nowPlayingTitle(),
        titleMedium:    LumioTypography.trackTitle(),
        bodyLarge:      LumioTypography.body(),
        bodyMedium:     LumioTypography.labelSecondary(),
        labelSmall:     LumioTypography.microLabel(),
        labelMedium:    LumioTypography.caption(),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3,
        thumbColor: LumioColors.brandCyan,
        activeTrackColor: LumioColors.brandCyan,
        inactiveTrackColor: LumioColors.textMuted,
        overlayColor: LumioColors.brandCyan.withOpacity(0.15),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      iconTheme: const IconThemeData(
        color: LumioColors.textSecondary,
        size: 24,
      ),
      dividerColor: const Color(0x0FFFFFFF),
      cardColor: LumioColors.bgLight,
    );
  }
}
