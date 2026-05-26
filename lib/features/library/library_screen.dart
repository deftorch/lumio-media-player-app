import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/effects.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/services/spotify_service.dart';
import '../../core/services/youtube_service.dart';
import '../../shared/models/track.dart';
import '../../shared/widgets/aurora_background.dart';
import '../now_playing/player_provider.dart';

// ═══════════════════════════════════════════════════════════════
// LIBRARY SCREEN
// Browse & select tracks from all sources
// Design ref: §9.2 Library
// ═══════════════════════════════════════════════════════════════

enum _LibraryFilter { all, local, spotify, liked }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  _LibraryFilter _filter = _LibraryFilter.all;
  String _query = '';
  List<Track> _searchResults = [];
  bool _isSearching = false;

  void _onSearchChanged(String query) async {
    setState(() {
      _query = query;
    });

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final List<Track> results = [];

      if (_filter == _LibraryFilter.spotify || _filter == _LibraryFilter.all) {
        final spotifyLoggedIn = await ref.read(spotifyServiceProvider).isLoggedIn();
        if (spotifyLoggedIn) {
          final spotifyTracks = await ref.read(spotifyServiceProvider).searchTracks(query);
          results.addAll(spotifyTracks);
        }
      }

      if (_filter == _LibraryFilter.all) {
        final ytTracks = await ref.read(youtubeServiceProvider).searchTracks(query);
        results.addAll(ytTracks);
      }

      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      debugPrint('Online search failed: $e');
      setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerProvider);
    final notifier    = ref.read(playerProvider.notifier);
    final colors      = ref.watch(trackColorsProvider);

    final localTracks = playerState.queue.where((t) {
      final matchFilter = switch (_filter) {
        _LibraryFilter.all     => true,
        _LibraryFilter.local   => t.source == TrackSource.local,
        _LibraryFilter.spotify => t.source == TrackSource.spotify,
        _LibraryFilter.liked   => playerState.likedIds.contains(t.id),
      };
      final matchQuery = _query.isEmpty ||
          t.title.toLowerCase().contains(_query.toLowerCase()) ||
          t.artist.toLowerCase().contains(_query.toLowerCase());
      return matchFilter && matchQuery;
    }).toList();

    final Map<String, Track> uniqueMap = {};
    for (final t in localTracks) {
      uniqueMap[t.id] = t;
    }
    for (final t in _searchResults) {
      if (_filter == _LibraryFilter.all ||
          (_filter == _LibraryFilter.spotify && t.source == TrackSource.spotify)) {
        uniqueMap[t.id] = t;
      }
    }
    final tracks = uniqueMap.values.toList();

    return Scaffold(
      backgroundColor: LumioColors.bgDeep,
      body: AuroraBackground(
        trackColor: colors.color,
        trackAccent: colors.accent,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  LumioSpacing.x2l, LumioSpacing.lg,
                  LumioSpacing.x2l, LumioSpacing.md,
                ),
                child: Row(
                  children: [
                    Text('LIBRARY', style: LumioTypography.pageHeading()),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.sync_rounded, color: LumioColors.textPrimary),
                      onPressed: () async {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Scanning local library...'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        await notifier.scanLocalTracks();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Library scan completed!'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LumioSpacing.x2l,
                  vertical: LumioSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchBar(
                      onChanged: _onSearchChanged,
                      trackColor: colors.color,
                    ),
                    if (_isSearching)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 8),
                        key: const ValueKey('searching_indicator'),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(colors.color),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Filter tabs
              _FilterTabs(
                selected: _filter,
                trackColor: colors.color,
                onSelect: (f) {
                  setState(() {
                    _filter = f;
                  });
                  if (_query.isNotEmpty) {
                    _onSearchChanged(_query);
                  }
                },
              ),

              const SizedBox(height: LumioSpacing.sm),

              // Track list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: LumioSpacing.lg,
                  ),
                  itemCount: tracks.length,
                  itemBuilder: (_, i) {
                    final t = tracks[i];
                    final isActive = playerState.currentTrack?.id == t.id;
                    return _TrackRow(
                      track: t,
                      isActive: isActive,
                      isPlaying: isActive && playerState.isPlaying,
                      isLiked: playerState.likedIds.contains(t.id),
                      trackColor: isActive ? colors.color : LumioColors.textTertiary,
                      onTap: () => notifier.play(t),
                      onLike: () => notifier.toggleLike(t.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onChanged, required this.trackColor});

  final ValueChanged<String> onChanged;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: LumioEffects.glassCard(borderRadius: 12),
      child: TextField(
        onChanged: onChanged,
        style: LumioTypography.body(color: LumioColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search tracks...',
          hintStyle: LumioTypography.body(color: LumioColors.textMuted),
          prefixIcon: const Icon(Icons.search_rounded,
              color: LumioColors.textTertiary, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: LumioSpacing.md,
            vertical: LumioSpacing.md,
          ),
        ),
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({
    required this.selected,
    required this.trackColor,
    required this.onSelect,
  });

  final _LibraryFilter selected;
  final Color trackColor;
  final ValueChanged<_LibraryFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    const filters = {
      _LibraryFilter.all:     'All',
      _LibraryFilter.local:   'Local',
      _LibraryFilter.spotify: 'Spotify',
      _LibraryFilter.liked:   'Liked',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: LumioSpacing.x2l),
      child: Row(
        children: filters.entries.map((e) {
          final isSelected = e.key == selected;
          return Padding(
            padding: const EdgeInsets.only(right: LumioSpacing.sm),
            child: GestureDetector(
              onTap: () => onSelect(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? trackColor.withOpacity(0.15)
                      : LumioColors.surfaceOverlay,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? trackColor.withOpacity(0.5)
                        : LumioColors.borderSubtle,
                  ),
                ),
                child: Text(
                  e.value,
                  style: LumioTypography.caption(
                    color: isSelected ? trackColor : LumioColors.textTertiary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.track,
    required this.isActive,
    required this.isPlaying,
    required this.isLiked,
    required this.trackColor,
    required this.onTap,
    required this.onLike,
  });

  final Track track;
  final bool isActive;
  final bool isPlaying;
  final bool isLiked;
  final Color trackColor;
  final VoidCallback onTap;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: LumioSpacing.sm),
        padding: const EdgeInsets.all(LumioSpacing.md),
        decoration: BoxDecoration(
          color: isActive
              ? trackColor.withOpacity(0.08)
              : LumioColors.surfaceOverlay,
          borderRadius: BorderRadius.circular(LumioRadius.card),
          border: Border(
            left: BorderSide(
              color: isActive ? trackColor : Colors.transparent,
              width: 2,
            ),
            top: BorderSide(color: LumioColors.borderSubtle, width: 1),
            right: BorderSide(color: LumioColors.borderSubtle, width: 1),
            bottom: BorderSide(color: LumioColors.borderSubtle, width: 1),
          ),
        ),
        child: Row(
          children: [
            // Mini art / waveform
            _MiniArt(
              track: track,
              isPlaying: isPlaying,
              isActive: isActive,
            ),

            const SizedBox(width: LumioSpacing.md),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    style: LumioTypography.trackTitle(
                      color: isActive
                          ? LumioColors.textPrimary
                          : LumioColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        track.artist,
                        style: LumioTypography.caption(),
                      ),
                      if (track.fileFormat != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: LumioColors.borderSubtle),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            track.fileFormat!,
                            style: LumioTypography.microLabel(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Source badge + duration
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: track.sourceColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    track.sourceLabel,
                    style: LumioTypography.microLabel(
                        color: track.sourceColor),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  track.formattedDuration,
                  style: LumioTypography.caption(),
                ),
              ],
            ),

            const SizedBox(width: LumioSpacing.sm),

            // Like
            GestureDetector(
              onTap: onLike,
              child: Icon(
                isLiked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isLiked ? trackColor : LumioColors.textTertiary,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniArt extends StatelessWidget {
  const _MiniArt({
    required this.track,
    required this.isPlaying,
    required this.isActive,
  });

  final Track track;
  final bool isPlaying;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final c = track.colors.color;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: RadialGradient(
          colors: [c.withOpacity(0.4), c.withOpacity(0.1)],
        ),
      ),
      child: Center(
        child: isPlaying
            ? _MiniWaveform(color: c)
            : Icon(Icons.music_note_rounded, color: c, size: 20),
      ),
    );
  }
}

class _MiniWaveform extends StatefulWidget {
  const _MiniWaveform({required this.color});
  final Color color;

  @override
  State<_MiniWaveform> createState() => _MiniWaveformState();
}

class _MiniWaveformState extends State<_MiniWaveform>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(4, (i) {
          final h = 6.0 + 10.0 * (0.5 + 0.5 * sin(_ctrl.value * pi + i * 0.8));
          return Container(
            width: 3,
            height: h,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}

// ignore: non_constant_identifier_names
double LumioRadius_card = 16.0;
// Re-export from spacing for local use
class LumioRadius {
  static const double card = 16.0;
}
