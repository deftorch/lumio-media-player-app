import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// LUMIO GLOW & SHADOW SYSTEM
// Depth via layered glow — never thick borders
// ═══════════════════════════════════════════════════════════════

class LumioEffects {
  LumioEffects._();

  /// Glow lemah — active border
  static List<BoxShadow> glowWeak(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.27), // 44 hex
          blurRadius: 12,
          spreadRadius: 0,
        ),
      ];

  /// Glow sedang — important elements
  static List<BoxShadow> glowMedium(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.53), // 88 hex
          blurRadius: 30,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: color.withOpacity(0.27), // 44 hex
          blurRadius: 60,
          spreadRadius: 0,
        ),
      ];

  /// Glow kuat — Play button, Album art
  static List<BoxShadow> glowStrong(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.33), // 55 hex
          blurRadius: 60,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: color.withOpacity(0.13), // 22 hex
          blurRadius: 120,
          spreadRadius: 0,
        ),
      ];

  /// Ambient glow — overall frame
  static List<BoxShadow> glowAmbient(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.13), // 22 hex
          blurRadius: 80,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.9),
          blurRadius: 120,
          offset: const Offset(0, 40),
        ),
      ];

  /// Glass card decoration
  static BoxDecoration glassCard({
    Color? borderColor,
    double borderRadius = 16,
    List<BoxShadow>? shadows,
  }) =>
      BoxDecoration(
        color: const Color(0x08FFFFFF), // surfaceOverlay
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? const Color(0x0FFFFFFF), // borderSubtle
          width: 1,
        ),
        boxShadow: shadows,
      );

  /// Text glow for now-playing title
  static List<Shadow> textGlow(Color color, {double intensity = 1.0}) => [
        Shadow(
          color: color.withOpacity(0.8 * intensity),
          blurRadius: 8,
        ),
        Shadow(
          color: color.withOpacity(0.4 * intensity),
          blurRadius: 20,
        ),
      ];
}
