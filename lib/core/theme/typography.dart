import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

// ═══════════════════════════════════════════════════════════════
// LUMIO TYPOGRAPHY SYSTEM
// Orbitron  → Display / Brand (logo, badge, timer)
// Syne      → Body / UI (titles, descriptions, nav)
// ═══════════════════════════════════════════════════════════════

class LumioTypography {
  LumioTypography._();

  // ── Display (Orbitron) ────────────────────────────────────────

  /// Logo, brand identity, big number stats
  static TextStyle orbitron({
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w700,
    Color color = LumioColors.textPrimary,
    double? letterSpacing,
  }) =>
      GoogleFonts.orbitron(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing ?? fontSize * 0.05,
      );

  // ── Body (Syne) ───────────────────────────────────────────────

  /// Standard UI text
  static TextStyle syne({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = LumioColors.textSecondary,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.syne(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  // ── Named Styles (Design Spec) ────────────────────────────────

  /// Micro label: 9px  — badge, status
  static TextStyle microLabel({Color? color}) => syne(
        fontSize: 9,
        fontWeight: FontWeight.w600,
        color: color ?? LumioColors.textTertiary,
        letterSpacing: 1.2,
      );

  /// Caption: 11px — timestamp, secondary metadata
  static TextStyle caption({Color? color}) => syne(
        fontSize: 11,
        color: color ?? LumioColors.textTertiary,
      );

  /// Label secondary: 12px — subtitle, third-level
  static TextStyle labelSecondary({Color? color}) => syne(
        fontSize: 12,
        color: color ?? LumioColors.textTertiary,
      );

  /// Body text: 14px — descriptions, list item details
  static TextStyle body({Color? color}) => syne(
        fontSize: 14,
        color: color ?? LumioColors.textSecondary,
        height: 1.5,
      );

  /// Track title in library: 15px
  static TextStyle trackTitle({Color? color}) => syne(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color ?? LumioColors.textPrimary,
      );

  /// Stats / big number: 20px  (Orbitron)
  static TextStyle stats({Color? color}) => orbitron(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: color ?? LumioColors.textPrimary,
      );

  /// Now Playing title: 22px
  static TextStyle nowPlayingTitle({Color? color}) => syne(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: color ?? LumioColors.textPrimary,
        letterSpacing: -0.3,
      );

  /// Page heading: 26px
  static TextStyle pageHeading({Color? color}) => syne(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: color ?? LumioColors.textPrimary,
        letterSpacing: -0.5,
      );

  /// Nav label (tab bar): small uppercase Orbitron
  static TextStyle navLabel({Color? color}) => orbitron(
        fontSize: 9,
        fontWeight: FontWeight.w600,
        color: color ?? LumioColors.textTertiary,
        letterSpacing: 1.0,
      );
}
