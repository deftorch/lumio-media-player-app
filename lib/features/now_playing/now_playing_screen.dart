import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/effects.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/aurora_background.dart';
import '../../shared/widgets/generative_album_art.dart';
import '../../shared/widgets/particle_system.dart';
import '../../shared/widgets/waveform_visualizer.dart';
import 'player_provider.dart';
import 'widgets/eq_panel.dart';
import 'widgets/player_controls.dart';

// ═══════════════════════════════════════════════════════════════
// NOW PLAYING SCREEN
// Design ref: §9.1 Now Playing (Home)
// ═══════════════════════════════════════════════════════════════

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state  = ref.watch(playerProvider);
    final notifier = ref.read(playerProvider.notifier);
    final colors = ref.watch(trackColorsProvider);
    final track  = state.currentTrack;

    if (track == null) return const _EmptyState();

    final c = colors.color;
    final a = colors.accent;

    return Scaffold(
      backgroundColor: LumioColors.bgDeep,
      body: AuroraBackground(
        trackColor: c,
        trackAccent: a,
        child: Stack(
          children: [
            // ── Particle system ────────────────────────────
            ParticleSystem(primaryColor: c, accentColor: a),

            // ── Main content ────────────────────────────────
            SafeArea(
              child: Column(
                children: [
                  // Status / Header
                  _Header(
                    showEq: state.showEq,
                    trackColor: c,
                    onEqToggle: notifier.toggleEq,
                  ),

                  // EQ Panel (expandable)
                  EQPanel(
                    values: state.eqValues,
                    onChanged: notifier.setEqBand,
                    trackColor: c,
                    isVisible: state.showEq,
                  ),

                  const Spacer(),

                  // Album Art
                  GenerativeAlbumArt(
                    trackColor: c,
                    trackAccent: a,
                    isPlaying: state.isPlaying,
                    sourceLabel: track.sourceLabel,
                    sourceColor: track.sourceColor,
                    size: MediaQuery.of(context).size.width * 0.72,
                  ),

                  const SizedBox(height: LumioSpacing.xl),

                  // Waveform
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: LumioSpacing.x2l,
                    ),
                    child: WaveformVisualizer(
                      isPlaying: state.isPlaying,
                      progress: state.progress,
                      trackColor: c,
                    ),
                  ),

                  const SizedBox(height: LumioSpacing.lg),

                  // Track Info
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: LumioSpacing.x2l,
                    ),
                    child: _TrackInfo(
                      title: track.title,
                      artist: track.artist,
                      genre: track.genre.name,
                      isLiked: state.likedIds.contains(track.id),
                      isPlaying: state.isPlaying,
                      trackColor: c,
                      onLike: () => notifier.toggleLike(track.id),
                    ),
                  ),

                  const SizedBox(height: LumioSpacing.lg),

                  // Progress Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: LumioSpacing.x2l,
                    ),
                    child: _ProgressSection(
                      progress: state.progress,
                      currentTime: state.currentTime,
                      duration: track.duration,
                      trackColor: c,
                      onSeek: notifier.seek,
                    ),
                  ),

                  const SizedBox(height: LumioSpacing.lg),

                  // Controls
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: LumioSpacing.lg,
                    ),
                    child: PlayerControls(
                      isPlaying: state.isPlaying,
                      shuffle: state.shuffle,
                      repeat: state.repeat,
                      trackColor: c,
                      onPlayPause: notifier.togglePlayPause,
                      onPrevious: notifier.previous,
                      onNext: notifier.next,
                      onShuffle: notifier.toggleShuffle,
                      onRepeat: notifier.cycleRepeat,
                    ),
                  ),

                  const SizedBox(height: LumioSpacing.lg),

                  // Volume
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: LumioSpacing.x2l,
                    ),
                    child: _VolumeSlider(
                      volume: state.volume,
                      trackColor: c,
                      onChanged: notifier.setVolume,
                    ),
                  ),

                  const SizedBox(height: LumioSpacing.x2l),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.showEq,
    required this.trackColor,
    required this.onEqToggle,
  });

  final bool showEq;
  final Color trackColor;
  final VoidCallback onEqToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: LumioSpacing.x2l,
        vertical: LumioSpacing.md,
      ),
      child: Row(
        children: [
          // Dynamic island style pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: LumioColors.surfaceOverlay,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: LumioColors.borderSubtle, width: 1),
            ),
            child: Text(
              'NOW PLAYING',
              style: LumioTypography.microLabel(color: LumioColors.textTertiary),
            ),
          ),
          const Spacer(),
          // EQ Toggle
          GestureDetector(
            onTap: onEqToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: showEq
                    ? trackColor.withOpacity(0.15)
                    : LumioColors.surfaceOverlay,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: showEq
                      ? trackColor.withOpacity(0.5)
                      : LumioColors.borderSubtle,
                  width: 1,
                ),
                boxShadow: showEq ? LumioEffects.glowWeak(trackColor) : null,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.equalizer_rounded,
                    size: 14,
                    color: showEq ? trackColor : LumioColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'EQ',
                    style: LumioTypography.microLabel(
                      color: showEq ? trackColor : LumioColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackInfo extends StatelessWidget {
  const _TrackInfo({
    required this.title,
    required this.artist,
    required this.genre,
    required this.isLiked,
    required this.isPlaying,
    required this.trackColor,
    required this.onLike,
  });

  final String title;
  final String artist;
  final String genre;
  final bool isLiked;
  final bool isPlaying;
  final Color trackColor;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Genre badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: trackColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: trackColor.withOpacity(0.3)),
                ),
                child: Text(
                  genre.toUpperCase(),
                  style: LumioTypography.microLabel(color: trackColor),
                ),
              ),
              const SizedBox(height: LumioSpacing.sm),
              // Title with glow when playing
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: LumioTypography.nowPlayingTitle().copyWith(
                  shadows: isPlaying
                      ? LumioEffects.textGlow(trackColor)
                      : null,
                ),
                child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(height: LumioSpacing.xs),
              Text(
                artist,
                style: LumioTypography.body(color: LumioColors.textSecondary),
              ),
            ],
          ),
        ),
        // Like button
        GestureDetector(
          onTap: onLike,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(10),
            child: Icon(
              isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isLiked ? trackColor : LumioColors.textTertiary,
              size: 26,
              shadows: isLiked ? LumioEffects.textGlow(trackColor) : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({
    required this.progress,
    required this.currentTime,
    required this.duration,
    required this.trackColor,
    required this.onSeek,
  });

  final double progress;
  final Duration currentTime;
  final Duration duration;
  final Color trackColor;
  final ValueChanged<double> onSeek;

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 3,
            thumbColor: trackColor,
            activeTrackColor: trackColor,
            inactiveTrackColor: LumioColors.textMuted,
            overlayColor: trackColor.withOpacity(0.15),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: onSeek,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_fmt(currentTime), style: LumioTypography.caption()),
            Text(_fmt(duration),    style: LumioTypography.caption()),
          ],
        ),
      ],
    );
  }
}

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({
    required this.volume,
    required this.trackColor,
    required this.onChanged,
  });

  final double volume;
  final Color trackColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.volume_down_rounded,
            color: LumioColors.textTertiary, size: 18),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 2,
              thumbColor: LumioColors.textSecondary,
              activeTrackColor: trackColor.withOpacity(0.7),
              inactiveTrackColor: LumioColors.textMuted,
              overlayColor: trackColor.withOpacity(0.1),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
            ),
            child: Slider(
              value: volume.clamp(0.0, 1.0),
              onChanged: onChanged,
            ),
          ),
        ),
        Icon(Icons.volume_up_rounded,
            color: LumioColors.textTertiary, size: 18),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: LumioColors.bgDeep,
      body: Center(
        child: Icon(
          Icons.music_off_rounded,
          color: LumioColors.textMuted,
          size: 64,
        ),
      ),
    );
  }
}
