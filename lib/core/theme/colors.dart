import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// LUMIO COLOR SYSTEM
// ═══════════════════════════════════════════════════════════════

class LumioColors {
  LumioColors._();

  // ── Base Background Colors ───────────────────────────────────
  static const Color bgDeep  = Color(0xFF040410); // Background utama tergelap
  static const Color bgMid   = Color(0xFF0D0D20); // Surface panel
  static const Color bgLight = Color(0xFF1A1A2E); // Card / raised surface

  // ── Surface & Border ─────────────────────────────────────────
  static const Color surfaceOverlay = Color(0x08FFFFFF); // Glass effect (3%)
  static const Color borderSubtle   = Color(0x0FFFFFFF); // Border default (6%)

  // ── Text Colors ───────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF); // 70%
  static const Color textTertiary  = Color(0x66FFFFFF); // 40%
  static const Color textMuted     = Color(0x40FFFFFF); // 25%

  // ── Brand / Default Accent ────────────────────────────────────
  static const Color brandCyan = Color(0xFF00F5FF);  // Electric Cyan

  // ── Genre Mood Palette ────────────────────────────────────────
  // Synthwave
  static const Color synthwaveColor  = Color(0xFF00F5FF);
  static const Color synthwaveAccent = Color(0xFFFF00AA);

  // Electronic
  static const Color electronicColor  = Color(0xFFFF2D55);
  static const Color electronicAccent = Color(0xFFFF9F00);

  // Ambient
  static const Color ambientColor  = Color(0xFFBF5FFF);
  static const Color ambientAccent = Color(0xFF00F5FF);

  // Drum & Bass
  static const Color dnbColor  = Color(0xFF00FF9D);
  static const Color dnbAccent = Color(0xFFFF00AA);

  // Glitch
  static const Color glitchColor  = Color(0xFFFF6B35);
  static const Color glitchAccent = Color(0xFF00F5FF);

  // ── Platform Brand Colors ─────────────────────────────────────
  static const Color spotifyGreen  = Color(0xFF1DB954);
  static const Color youtubeRed    = Color(0xFFFF0000);
  static const Color localPurple   = Color(0xFFBF5FFF);
}

// ═══════════════════════════════════════════════════════════════
// DYNAMIC TRACK COLORS
// Applied across the entire UI when a track is playing
// ═══════════════════════════════════════════════════════════════

class TrackColors {
  const TrackColors({
    required this.color,
    required this.accent,
  });

  final Color color;
  final Color accent;

  // Border glow color (44 hex opacity ≈ 27%)
  Color get borderGlow  => color.withOpacity(0.27);

  // Glow weak (44 = 27%)
  Color get glowWeak    => color.withOpacity(0.27);

  // Glow medium (88 = 53%)
  Color get glowMedium  => color.withOpacity(0.53);

  // Glow strong (55 = 33%)
  Color get glowStrong  => color.withOpacity(0.33);

  // Aurora/ambient (22 = 13%)
  Color get glowAmbient => color.withOpacity(0.13);

  // Aurora accent (12 = 7%)
  Color get accentAurora => accent.withOpacity(0.07);

  static const TrackColors defaultColors = TrackColors(
    color:  LumioColors.synthwaveColor,
    accent: LumioColors.synthwaveAccent,
  );

  static const Map<String, TrackColors> genreDefaults = {
    'synthwave':  TrackColors(color: LumioColors.synthwaveColor,  accent: LumioColors.synthwaveAccent),
    'electronic': TrackColors(color: LumioColors.electronicColor, accent: LumioColors.electronicAccent),
    'ambient':    TrackColors(color: LumioColors.ambientColor,    accent: LumioColors.ambientAccent),
    'dnb':        TrackColors(color: LumioColors.dnbColor,        accent: LumioColors.dnbAccent),
    'glitch':     TrackColors(color: LumioColors.glitchColor,     accent: LumioColors.glitchAccent),
  };
}
