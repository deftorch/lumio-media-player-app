import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/colors.dart';

// ═══════════════════════════════════════════════════════════════
// AURORA BACKGROUND
// Three radial-gradient layers that pulse with track colors
// Design ref: §7.2 Aurora Background
// ═══════════════════════════════════════════════════════════════

class AuroraBackground extends StatefulWidget {
  const AuroraBackground({
    super.key,
    required this.trackColor,
    required this.trackAccent,
    this.child,
  });

  final Color trackColor;
  final Color trackAccent;
  final Widget? child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _auraAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _auraAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _auraAnimation,
      builder: (context, child) {
        final pulse = _auraAnimation.value;
        final color  = widget.trackColor;
        final accent = widget.trackAccent;

        return Container(
          decoration: BoxDecoration(
            color: LumioColors.bgDeep,
            gradient: RadialGradient(
              // Layer 1: top-left (color at 20% 20%)
              center: const Alignment(-0.6, -0.6),
              radius: 1.2 * pulse,
              colors: [
                color.withOpacity(0.08 * pulse),
                Colors.transparent,
              ],
              stops: const [0.0, 1.0],
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                // Layer 2: bottom-right (accent at 80% 80%)
                center: const Alignment(0.6, 0.6),
                radius: 1.1 * pulse,
                colors: [
                  accent.withOpacity(0.07 * pulse),
                  Colors.transparent,
                ],
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  // Layer 3: top-center (color at 50% 0%)
                  center: const Alignment(0.0, -0.9),
                  radius: 0.9 * pulse,
                  colors: [
                    color.withOpacity(0.05 * pulse),
                    Colors.transparent,
                  ],
                ),
              ),
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
