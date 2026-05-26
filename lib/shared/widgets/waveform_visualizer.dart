import 'dart:math';
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// WAVEFORM VISUALIZER
// 20 vertical bars with ripple delay animation
// Design ref: §7.3 Waveform Visualizer
// ═══════════════════════════════════════════════════════════════

class WaveformVisualizer extends StatefulWidget {
  const WaveformVisualizer({
    super.key,
    required this.isPlaying,
    required this.progress,
    required this.trackColor,
    this.barCount = 20,
    this.height = 40,
    this.width = double.infinity,
  });

  final bool isPlaying;
  final double progress; // 0.0 – 1.0
  final Color trackColor;
  final int barCount;
  final double height;
  final double width;

  @override
  State<WaveformVisualizer> createState() => _WaveformVisualizerState();
}

class _WaveformVisualizerState extends State<WaveformVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    if (widget.isPlaying) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(WaveformVisualizer old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying != old.isPlaying) {
      if (widget.isPlaying) {
        _ctrl.repeat(reverse: true);
      } else {
        _ctrl.animateTo(0.0, duration: const Duration(milliseconds: 300));
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(widget.barCount, (i) {
              final isPast = (i / widget.barCount) < widget.progress;
              final barColor = isPast
                  ? widget.trackColor
                  : widget.trackColor.withOpacity(0.2);

              double barHeight;
              if (!widget.isPlaying) {
                barHeight = 4; // minimum when paused
              } else {
                // Sine wave with per-bar phase offset for ripple effect
                final phase  = i / widget.barCount * 2 * pi;
                final wave   = sin(_ctrl.value * pi + phase);
                final min    = 0.15;
                final max    = 0.95;
                barHeight = widget.height * (min + (max - min) * ((wave + 1) / 2));
              }

              return AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: 3,
                height: barHeight.clamp(4.0, widget.height),
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: isPast && widget.isPlaying
                      ? [
                          BoxShadow(
                            color: widget.trackColor.withOpacity(0.5),
                            blurRadius: 4,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
