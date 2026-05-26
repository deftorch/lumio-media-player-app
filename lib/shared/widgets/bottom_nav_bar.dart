import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/effects.dart';
import '../../core/theme/typography.dart';

// ═══════════════════════════════════════════════════════════════
// LUMIO BOTTOM NAV BAR
// Tabs: HOME | VIDEO | AUDIO | PLAYLIST | MORE
// Design ref: §8.1 Tab Bar
// ═══════════════════════════════════════════════════════════════

class LumioBottomNavBar extends StatelessWidget {
  const LumioBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.trackColor,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color trackColor;

  static const _tabs = [
    (Icons.home_rounded,          Icons.home_outlined,          'HOME'),
    (Icons.play_circle_filled,    Icons.play_circle_outline,    'VIDEO'),
    (Icons.music_note_rounded,    Icons.music_note_outlined,    'AUDIO'),
    (Icons.queue_music_rounded,   Icons.queue_music_outlined,   'PLAYLIST'),
    (Icons.more_horiz_rounded,    Icons.more_horiz_rounded,     'MORE'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: LumioColors.bgMid.withOpacity(0.95),
        border: Border(
          top: BorderSide(color: LumioColors.borderSubtle, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_tabs.length, (i) {
          final isSelected = i == currentIndex;
          final tab = _tabs[i];

          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? trackColor.withOpacity(0.13) // {track.color}22
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected
                          ? Border.all(
                              color: trackColor.withOpacity(0.3),
                              width: 1,
                            )
                          : null,
                      boxShadow: isSelected
                          ? LumioEffects.glowWeak(trackColor)
                          : null,
                    ),
                    child: Icon(
                      isSelected ? tab.$1 : tab.$2,
                      color: isSelected ? trackColor : LumioColors.textTertiary,
                      size: 22,
                      shadows: isSelected
                          ? LumioEffects.textGlow(trackColor, intensity: 0.6)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tab.$3,
                    style: LumioTypography.navLabel(
                      color: isSelected ? trackColor : LumioColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
