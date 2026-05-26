import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../../shared/models/track.dart';

class YouTubeService {
  final _yt = YoutubeExplode();

  Future<List<Track>> searchTracks(String query) async {
    try {
      final searchResult = await _yt.search.search(query);
      final List<Track> tracks = [];
      
      for (final video in searchResult.take(15)) {
        tracks.add(Track(
          id: 'youtube_${video.id.value}',
          title: video.title,
          artist: video.author,
          duration: video.duration ?? Duration.zero,
          source: TrackSource.youtube,
          artworkUrl: video.thumbnails.highResUrl,
          genre: TrackGenre.unknown,
        ));
      }
      return tracks;
    } catch (e) {
      debugPrint('YouTube search failed: $e');
      return [];
    }
  }

  Future<String?> getAudioStreamUrl(String videoId) async {
    try {
      final manifest = await _yt.videos.streamsClient.getManifest(videoId);
      final audioOnly = manifest.audioOnly;
      if (audioOnly.isNotEmpty) {
        final bestAudio = audioOnly.withHighestBitrate();
        return bestAudio.url.toString();
      }
    } catch (e) {
      debugPrint('Failed to extract YouTube audio stream for $videoId: $e');
    }
    return null;
  }

  void dispose() {
    _yt.close();
  }
}

// ── Providers ─────────────────────────────────────────────────

final youtubeServiceProvider = Provider<YouTubeService>((ref) {
  final service = YouTubeService();
  ref.onDispose(() => service.dispose());
  return service;
});
