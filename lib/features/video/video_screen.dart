import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/effects.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/services/youtube_service.dart';
import '../../shared/widgets/aurora_background.dart';
import '../../shared/models/track.dart';
import '../now_playing/player_provider.dart';

class VideoScreen extends ConsumerStatefulWidget {
  const VideoScreen({super.key});

  @override
  ConsumerState<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends ConsumerState<VideoScreen> {
  List<Track> _videos = [];
  bool _isSearching = false;
  
  YoutubePlayerController? _ytController;
  String? _activeVideoId;

  @override
  void dispose() {
    _ytController?.dispose();
    super.dispose();
  }

  void _searchVideos(String query) async {
    if (query.isEmpty) return;
    setState(() => _isSearching = true);
    
    final results = await ref.read(youtubeServiceProvider).searchTracks(query);
    setState(() {
      _videos = results;
      _isSearching = false;
    });
  }

  void _playVideo(String videoId) {
    // Stop the background audio player
    ref.read(playerProvider.notifier).pause();

    setState(() {
      _activeVideoId = videoId;
      _ytController?.dispose();
      _ytController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          autoPlay: true,
          mute: false,
          isLive: false,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(trackColorsProvider);

    return Scaffold(
      backgroundColor: LumioColors.bgDeep,
      body: AuroraBackground(
        trackColor: colors.color,
        trackAccent: colors.accent,
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  LumioSpacing.x2l, LumioSpacing.lg,
                  LumioSpacing.x2l, LumioSpacing.md,
                ),
                child: Row(
                  children: [
                    Text('YOUTUBE VIDEO', style: LumioTypography.pageHeading()),
                  ],
                ),
              ),

              // Active Player Panel
              if (_activeVideoId != null && _ytController != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: LumioSpacing.lg),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.color.withValues(alpha: 0.3)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: YoutubePlayer(
                      controller: _ytController!,
                      showVideoProgressIndicator: true,
                      progressIndicatorColor: colors.color,
                    ),
                  ),
                ),

              // Search Input
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LumioSpacing.x2l,
                  vertical: LumioSpacing.md,
                ),
                child: Container(
                  decoration: LumioEffects.glassCard(borderRadius: 12),
                  child: TextField(
                    onSubmitted: _searchVideos,
                    style: LumioTypography.body(color: LumioColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search YouTube music videos...',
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
                ),
              ),

              // List of videos
              Expanded(
                child: _isSearching
                    ? Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(colors.color),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: LumioSpacing.lg,
                        ),
                        itemCount: _videos.length,
                        itemBuilder: (context, i) {
                          final v = _videos[i];
                          final videoId = v.id.replaceAll('youtube_', '');
                          final isActive = _activeVideoId == videoId;

                          return GestureDetector(
                            onTap: () => _playVideo(videoId),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(bottom: LumioSpacing.sm),
                              padding: const EdgeInsets.all(LumioSpacing.md),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? colors.color.withValues(alpha: 0.08)
                                    : LumioColors.surfaceOverlay,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isActive ? colors.color : LumioColors.borderSubtle,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Video Thumbnail
                                  Container(
                                    width: 80,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: LumioColors.bgMid,
                                      image: v.artworkUrl != null
                                          ? DecorationImage(
                                              image: NetworkImage(v.artworkUrl!),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: v.artworkUrl == null
                                        ? const Icon(Icons.play_arrow_rounded)
                                        : null,
                                  ),
                                  const SizedBox(width: LumioSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          v.title,
                                          style: LumioTypography.trackTitle(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          v.artist,
                                          style: LumioTypography.caption(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
