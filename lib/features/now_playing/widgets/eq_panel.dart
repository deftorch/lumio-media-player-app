import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/effects.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';

// ═══════════════════════════════════════════════════════════════
// EQ PANEL
// 5-band parametric EQ: ±6dB per band
// Design ref: §11.2 Equalizer, §9.1 EQPanel
// Bands: 60Hz | 250Hz | 1kHz | 4kHz | 16kHz
// ═══════════════════════════════════════════════════════════════

const _kBandLabels = ['60Hz', '250Hz', '1kHz', '4kHz', '16kHz'];
const _kBandNames  = ['Sub Bass', 'Bass', 'Mid', 'Hi-Mid', 'Air'];

class EQPanel extends StatelessWidget {
  const EQPanel({
    super.key,
    required this.values,
    required this.onChanged,
    required this.trackColor,
    required this.isVisible,
  });

  final List<double> values;     // 5 values, ±6.0 dB
  final void Function(int band, double value) onChanged;
  final Color trackColor;
  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: isVisible
          ? Container(
              margin: const EdgeInsets.symmetric(
                horizontal: LumioSpacing.lg,
                vertical: LumioSpacing.sm,
              ),
              padding: const EdgeInsets.all(LumioSpacing.lg),
              decoration: LumioEffects.glassCard(
                borderColor: trackColor.withOpacity(0.3),
                borderRadius: 16,
                shadows: LumioEffects.glowWeak(trackColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.equalizer_rounded,
                        color: trackColor,
                        size: 16,
                      ),
                      const SizedBox(width: LumioSpacing.xs),
                      Text(
                        'EQUALIZER',
                        style: LumioTypography.microLabel(color: trackColor),
                      ),
                      const Spacer(),
                      _PresetChips(trackColor: trackColor),
                    ],
                  ),
                  const SizedBox(height: LumioSpacing.md),
                  Row(
                    children: List.generate(5, (i) {
                      return Expanded(
                        child: _BandSlider(
                          label: _kBandLabels[i],
                          name: _kBandNames[i],
                          value: values[i],
                          trackColor: trackColor,
                          onChanged: (v) => onChanged(i, v),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _BandSlider extends StatelessWidget {
  const _BandSlider({
    required this.label,
    required this.name,
    required this.value,
    required this.trackColor,
    required this.onChanged,
  });

  final String label;
  final String name;
  final double value;
  final Color trackColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final dbText = value >= 0
        ? '+${value.toStringAsFixed(1)}'
        : value.toStringAsFixed(1);

    return Column(
      children: [
        Text(
          dbText,
          style: LumioTypography.microLabel(
            color: value.abs() > 0.1 ? trackColor : LumioColors.textTertiary,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 80,
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 2,
                thumbColor: value.abs() > 0.1 ? trackColor : LumioColors.textTertiary,
                activeTrackColor: trackColor,
                inactiveTrackColor: LumioColors.textMuted,
                overlayColor: trackColor.withOpacity(0.15),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              ),
              child: Slider(
                value: value,
                min: -6.0,
                max: 6.0,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: LumioTypography.microLabel()),
      ],
    );
  }
}

class _PresetChips extends StatelessWidget {
  const _PresetChips({required this.trackColor});
  final Color trackColor;

  static const _presets = ['Flat', 'Bass', 'Vocal', 'Concert', 'Electronic'];

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: 'Flat',
      dropdownColor: LumioColors.bgMid,
      underline: const SizedBox.shrink(),
      icon: Icon(Icons.expand_more, color: trackColor, size: 16),
      style: LumioTypography.caption(color: trackColor),
      items: _presets
          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
          .toList(),
      onChanged: (_) {},
    );
  }
}
