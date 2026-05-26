import 'dart:math';
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// PARTICLE SYSTEM
// 18 particles floating bottom→top
// Design ref: §7.1 Particle System
// ═══════════════════════════════════════════════════════════════

class _Particle {
  _Particle({required Random rng, required Color primary, required Color accent})
      : size     = 1.0 + rng.nextDouble() * 4.0,
        startX   = rng.nextDouble(),
        duration = Duration(milliseconds: 8000 + rng.nextInt(10000)),
        delay    = Duration(milliseconds: rng.nextInt(8000)),
        opacity  = 0.1 + rng.nextDouble() * 0.4,
        color    = rng.nextInt(3) == 0
            ? Colors.white
            : (rng.nextBool() ? primary : accent);

  final double size;
  final double startX;
  final Duration duration;
  final Duration delay;
  final double opacity;
  final Color color;
}

class ParticleSystem extends StatefulWidget {
  const ParticleSystem({
    super.key,
    required this.primaryColor,
    required this.accentColor,
    this.particleCount = 18,
  });

  final Color primaryColor;
  final Color accentColor;
  final int particleCount;

  @override
  State<ParticleSystem> createState() => _ParticleSystemState();
}

class _ParticleSystemState extends State<ParticleSystem> {
  late List<_Particle> _particles;
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _buildParticles();
  }

  @override
  void didUpdateWidget(ParticleSystem old) {
    super.didUpdateWidget(old);
    if (old.primaryColor != widget.primaryColor ||
        old.accentColor != widget.accentColor) {
      _buildParticles();
    }
  }

  void _buildParticles() {
    _particles = List.generate(
      widget.particleCount,
      (_) => _Particle(
        rng: _rng,
        primary: widget.primaryColor,
        accent: widget.accentColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: _particles
            .map((p) => _ParticleWidget(particle: p))
            .toList(),
      ),
    );
  }
}

class _ParticleWidget extends StatefulWidget {
  const _ParticleWidget({required this.particle});
  final _Particle particle;

  @override
  State<_ParticleWidget> createState() => _ParticleWidgetState();
}

class _ParticleWidgetState extends State<_ParticleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _y;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    final p = widget.particle;

    _ctrl = AnimationController(vsync: this, duration: p.duration);

    _y = Tween<double>(begin: 1.1, end: -0.1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.linear));

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: p.opacity), weight: 15),
      TweenSequenceItem(tween: Tween(begin: p.opacity, end: p.opacity), weight: 70),
      TweenSequenceItem(tween: Tween(begin: p.opacity, end: 0.0), weight: 15),
    ]).animate(_ctrl);

    Future.delayed(p.delay, () {
      if (mounted) _ctrl.repeat();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.particle;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Positioned(
          left: MediaQuery.of(context).size.width * p.startX,
          top: MediaQuery.of(context).size.height * _y.value,
          child: Opacity(
            opacity: _opacity.value,
            child: Container(
              width: p.size,
              height: p.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.color,
                boxShadow: [
                  BoxShadow(
                    color: p.color.withOpacity(0.6),
                    blurRadius: p.size * 2,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
