import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/effects.dart';

// ═══════════════════════════════════════════════════════════════
// GENERATIVE ALBUM ART
// Design ref: §7.4 Album Art System
// - Background gradient (color + accent)
// - 4 floating orbs
// - Animated conic border (when playing)
// - Center music icon (rotates when playing)
// - Source badge (top-right)
// ═══════════════════════════════════════════════════════════════

class GenerativeAlbumArt extends StatefulWidget {
  const GenerativeAlbumArt({
    super.key,
    required this.trackColor,
    required this.trackAccent,
    required this.isPlaying,
    required this.sourceLabel,
    required this.sourceColor,
    this.size = 280,
    this.artworkUrl,
  });

  final Color trackColor;
  final Color trackAccent;
  final bool isPlaying;
  final String sourceLabel;
  final Color sourceColor;
  final double size;
  final String? artworkUrl;

  @override
  State<GenerativeAlbumArt> createState() => _GenerativeAlbumArtState();
}

class _GenerativeAlbumArtState extends State<GenerativeAlbumArt>
    with TickerProviderStateMixin {
  late AnimationController _spinCtrl;     // icon rotation
  late AnimationController _borderCtrl;   // conic border spin
  late AnimationController _orbCtrl;      // floating orbs

  @override
  void initState() {
    super.initState();

    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _borderCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _orbCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    if (widget.isPlaying) {
      _spinCtrl.repeat();
      _borderCtrl.repeat();
    }
  }

  @override
  void didUpdateWidget(GenerativeAlbumArt old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying != old.isPlaying) {
      if (widget.isPlaying) {
        _spinCtrl.repeat();
        _borderCtrl.repeat();
      } else {
        _spinCtrl.stop();
        _borderCtrl.stop();
      }
    }
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _borderCtrl.dispose();
    _orbCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final radius = 28.0;

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Glow container ───────────────────────────────────
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: LumioEffects.glowStrong(widget.trackColor),
            ),
          ),

          // ── Spinning conic border ─────────────────────────
          AnimatedBuilder(
            animation: _borderCtrl,
            builder: (context, child) {
              return Transform.rotate(
                angle: _borderCtrl.value * 2 * pi,
                child: Container(
                  width: s,
                  height: s,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    gradient: SweepGradient(
                      colors: [
                        widget.trackColor,
                        widget.trackAccent,
                        widget.trackColor.withOpacity(0.1),
                        widget.trackColor,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // ── Art surface (2px inside border) ──────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(radius - 2),
            child: SizedBox(
              width: s - 4,
              height: s - 4,
              child: Stack(
                children: [
                  // Background gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          widget.trackColor.withOpacity(0.3),
                          widget.trackAccent.withOpacity(0.2),
                          Colors.black,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),

                  // Floating orbs
                  ..._buildOrbs(s),

                  // Center icon
                  Center(
                    child: AnimatedBuilder(
                      animation: _spinCtrl,
                      builder: (_, child) => Transform.rotate(
                        angle: _spinCtrl.value * 2 * pi,
                        child: child,
                      ),
                      child: Icon(
                        Icons.music_note_rounded,
                        size: s * 0.35,
                        color: widget.trackColor.withOpacity(0.8),
                        shadows: LumioEffects.textGlow(widget.trackColor),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Source badge (top-right) ──────────────────────
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: widget.sourceColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: widget.sourceColor.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Text(
                widget.sourceLabel,
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: widget.sourceColor,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildOrbs(double s) {
    final orbConfigs = [
      (0.2, 0.2, 0.35),
      (0.7, 0.3, 0.28),
      (0.3, 0.7, 0.30),
      (0.75, 0.75, 0.25),
    ];

    return orbConfigs.asMap().entries.map((e) {
      final i = e.key;
      final (cx, cy, sizeFactor) = e.value;
      final orbSize = s * sizeFactor;

      return AnimatedBuilder(
        animation: _orbCtrl,
        builder: (_, __) {
          final t = _orbCtrl.value;
          final offset = sin(t * pi + i * pi / 2) * 12;

          return Positioned(
            left: s * cx - orbSize / 2 + (i.isEven ? offset : -offset),
            top:  s * cy - orbSize / 2 + offset * 0.5,
            child: Container(
              width: orbSize,
              height: orbSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (i.isEven ? widget.trackColor : widget.trackAccent)
                        .withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          );
        },
      );
    }).toList();
  }
}
