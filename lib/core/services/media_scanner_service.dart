import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../shared/models/track.dart';

class MediaScannerService {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  static const _boxName = 'local_tracks_cache';

  Future<bool> requestPermission() async {
    if (kIsWeb) return true;

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Check status of new Android 13+ audio permission
      final status = await Permission.audio.status;
      if (status.isGranted) return true;

      final requestStatus = await Permission.audio.request();
      if (requestStatus.isGranted) return true;

      // Fallback for Android 12 and below
      final storageStatus = await Permission.storage.request();
      return storageStatus.isGranted;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final status = await Permission.mediaLibrary.request();
      return status.isGranted;
    }
    return true;
  }

  Future<List<Track>> scanLocalTracks() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) {
      debugPrint('No storage/media permission to scan tracks');
      return [];
    }

    try {
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      // Filter out songs less than 10 seconds to avoid system notification sounds / ringtones
      final filteredSongs = songs.where((s) => (s.duration ?? 0) > 10000).toList();
      final tracks = filteredSongs.map((s) => _mapSongToTrack(s)).toList();

      // Cache tracks in Hive
      final box = await Hive.openBox(_boxName);
      final jsonList = tracks.map((t) => t.toJson()).toList();
      await box.put('tracks', jsonList);

      return tracks;
    } catch (e) {
      debugPrint('Error scanning local tracks: $e');
      return [];
    }
  }

  Future<List<Track>> getCachedTracks() async {
    try {
      final box = await Hive.openBox(_boxName);
      final rawList = box.get('tracks') as List?;
      if (rawList == null) return [];

      return rawList.map((item) {
        final Map<String, dynamic> json = Map<String, dynamic>.from(item as Map);
        return Track.fromJson(json);
      }).toList();
    } catch (e) {
      debugPrint('Error reading cached tracks: $e');
      return [];
    }
  }

  Track _mapSongToTrack(SongModel song) {
    // Determine genre dynamically from metadata fields if possible, or fallback
    TrackGenre genre = TrackGenre.unknown;
    final titleLower = song.title.toLowerCase();
    
    if (titleLower.contains('synth') || titleLower.contains('retro') || titleLower.contains('wave')) {
      genre = TrackGenre.synthwave;
    } else if (titleLower.contains('ambient') || titleLower.contains('chill') || titleLower.contains('drift')) {
      genre = TrackGenre.ambient;
    } else if (titleLower.contains('electro') || titleLower.contains('pulse') || titleLower.contains('circuit')) {
      genre = TrackGenre.electronic;
    } else if (titleLower.contains('core') || titleLower.contains('dnb') || titleLower.contains('drum')) {
      genre = TrackGenre.dnb;
    } else if (titleLower.contains('glitch') || titleLower.contains('error')) {
      genre = TrackGenre.glitch;
    }

    String? format;
    if (song.data.contains('.')) {
      format = song.data.split('.').last.toUpperCase();
    }

    return Track(
      id: song.id.toString(),
      title: song.title,
      artist: song.artist ?? 'Unknown Artist',
      duration: Duration(milliseconds: song.duration ?? 0),
      source: TrackSource.local,
      albumTitle: song.album,
      localPath: song.data,
      genre: genre,
      fileFormat: format,
      bitrate: 320, // default placeholder
    );
  }
}

// ── Providers ─────────────────────────────────────────────────

final mediaScannerProvider = Provider<MediaScannerService>((ref) => MediaScannerService());
