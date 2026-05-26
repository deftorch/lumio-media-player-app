import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/effects.dart';
import '../player_provider.dart';

// ═══════════════════════════════════════════════════════════════
// PLAYER CONTROLS
// shuffle | prev | play/pause | next | repeat
// Design ref: §9.1 PlayerControls
// ═══════════════════════════════════════════════════════════════

class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.isPlaying,
    required this.shuffle,
    required this.repeat,
    required this.trackColor,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    required this.onShuffle,
    required this.onRepeat,
  });

  final bool isPlaying;
  final bool shuffle;
  final PlayerRepeatMode repeat;
  final Color trackColor;
  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onShuffle;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ── Shuffle ───────────────────────────────────────────
        _ControlButton(
          icon: Icons.shuffle_rounded,
          size: 22,
          isActive: shuffle,
          activeColor: trackColor,
          onTap: onShuffle,
        ),

        // ── Previous ──────────────────────────────────────────
        _ControlButton(
          icon: Icons.skip_previous_rounded,
          size: 34,
          onTap: onPrevious,
        ),

        // ── Play / Pause (primary) ────────────────────────────
        _PlayButton(
          isPlaying: isPlaying,
          trackColor: trackColor,
          onTap: onPlayPause,
        ),

        // ── Next ──────────────────────────────────────────────
        _ControlButton(
          icon: Icons.skip_next_rounded,
          size: 34,
          onTap: onNext,
        ),

        // ── Repeat ────────────────────────────────────────────
        _ControlButton(
          icon: repeat == PlayerRepeatMode.one
              ? Icons.repeat_one_rounded
              : Icons.repeat_rounded,
          size: 22,
          isActive: repeat != PlayerRepeatMode.off,
          activeColor: trackColor,
          onTap: onRepeat,
        ),
      ],
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.isPlaying,
    required this.trackColor,
    required this.onTap,
  });

  final bool isPlaying;
  final Color trackColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [trackColor, trackColor.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: LumioEffects.glowStrong(trackColor),
        ),
        child: Icon(
          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: LumioColors.bgDeep,
          size: 34,
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.size,
    required this.onTap,
    this.isActive = false,
    this.activeColor,
  });

  final IconData icon;
  final double size;
  final VoidCallback onTap;
  final bool isActive;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          icon,
          size: size,
          color: isActive
              ? (activeColor ?? LumioColors.textPrimary)
              : LumioColors.textSecondary,
          shadows: isActive && activeColor != null
              ? LumioEffects.textGlow(activeColor!, intensity: 0.7)
              : null,
        ),
      ),
    );
  }
}
