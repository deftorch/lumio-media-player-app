// ═══════════════════════════════════════════════════════════════
// LUMIO SPACING SYSTEM
// Base unit: 4px (multiples)
// ═══════════════════════════════════════════════════════════════

class LumioSpacing {
  LumioSpacing._();

  static const double xs  = 4.0;   // gap micro
  static const double sm  = 8.0;   // gap within component
  static const double md  = 12.0;  // gap between elements in a group
  static const double lg  = 16.0;  // component padding
  static const double xl  = 20.0;  // section padding
  static const double x2l = 24.0;  // page padding
  static const double x3l = 32.0;  // gap between major sections
}

// ═══════════════════════════════════════════════════════════════
// LUMIO BORDER RADIUS SYSTEM
// ═══════════════════════════════════════════════════════════════

class LumioRadius {
  LumioRadius._();

  static const double badge      = 8.0;   // Badge, small tag
  static const double chip       = 12.0;  // Small button, chip
  static const double navToggle  = 14.0;  // Nav button (EQ toggle)
  static const double card       = 16.0;  // Small card, list item
  static const double cardLarge  = 20.0;  // Large card, panel
  static const double albumArt   = 28.0;  // Album art
  static const double pill       = 50.0;  // Phone frame / large pill
  static const double circle     = 999.0; // Round buttons (play, icon)
}
