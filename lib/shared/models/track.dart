import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

// ═══════════════════════════════════════════════════════════════
// TRACK MODEL
// Unified model for Local / Spotify / YouTube tracks
// ═══════════════════════════════════════════════════════════════

enum TrackSource { local, spotify, youtube }

enum TrackGenre {
  synthwave,
  electronic,
  ambient,
  dnb,
  glitch,
  unknown,
}

class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    required this.source,
    this.albumTitle,
    this.artworkUrl,
    this.localPath,
    this.streamUrl,
    this.genre = TrackGenre.synthwave,
    this.bpm,
    this.bitrate,
    this.fileFormat,
    this.isLiked = false,
  });

  final String id;
  final String title;
  final String artist;
  final Duration duration;
  final TrackSource source;
  final String? albumTitle;
  final String? artworkUrl;
  final String? localPath;     // for local tracks
  final String? streamUrl;     // for Spotify / YouTube
  final TrackGenre genre;
  final int? bpm;
  final int? bitrate;
  final String? fileFormat;    // MP3, FLAC, AAC, etc.
  final bool isLiked;

  /// Dynamic colors extracted from genre or album art
  TrackColors get colors => TrackColors.genreDefaults[genre.name] ??
      TrackColors.defaultColors;

  String get formattedDuration {
    final m = duration.inMinutes;
    final s = duration.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get sourceLabel {
    switch (source) {
      case TrackSource.local:    return 'LOCAL';
      case TrackSource.spotify:  return 'SPOTIFY';
      case TrackSource.youtube:  return 'YOUTUBE';
    }
  }

  Color get sourceColor {
    switch (source) {
      case TrackSource.local:    return LumioColors.localPurple;
      case TrackSource.spotify:  return LumioColors.spotifyGreen;
      case TrackSource.youtube:  return LumioColors.youtubeRed;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'durationMs': duration.inMilliseconds,
        'source': source.name,
        'albumTitle': albumTitle,
        'artworkUrl': artworkUrl,
        'localPath': localPath,
        'streamUrl': streamUrl,
        'genre': genre.name,
        'bpm': bpm,
        'bitrate': bitrate,
        'fileFormat': fileFormat,
        'isLiked': isLiked,
      };

  factory Track.fromJson(Map<String, dynamic> json) => Track(
        id: json['id'] as String,
        title: json['title'] as String,
        artist: json['artist'] as String,
        duration: Duration(milliseconds: json['durationMs'] as int),
        source: TrackSource.values.byName(json['source'] as String),
        albumTitle: json['albumTitle'] as String?,
        artworkUrl: json['artworkUrl'] as String?,
        localPath: json['localPath'] as String?,
        streamUrl: json['streamUrl'] as String?,
        genre: TrackGenre.values.byName(json['genre'] as String? ?? 'synthwave'),
        bpm: json['bpm'] as int?,
        bitrate: json['bitrate'] as int?,
        fileFormat: json['fileFormat'] as String?,
        isLiked: json['isLiked'] as bool? ?? false,
      );

  Track copyWith({
    String? id,
    String? title,
    String? artist,
    Duration? duration,
    TrackSource? source,
    String? albumTitle,
    String? artworkUrl,
    String? localPath,
    String? streamUrl,
    TrackGenre? genre,
    int? bpm,
    int? bitrate,
    String? fileFormat,
    bool? isLiked,
  }) =>
      Track(
        id:          id          ?? this.id,
        title:       title       ?? this.title,
        artist:      artist      ?? this.artist,
        duration:    duration    ?? this.duration,
        source:      source      ?? this.source,
        albumTitle:  albumTitle  ?? this.albumTitle,
        artworkUrl:  artworkUrl  ?? this.artworkUrl,
        localPath:   localPath   ?? this.localPath,
        streamUrl:   streamUrl   ?? this.streamUrl,
        genre:       genre       ?? this.genre,
        bpm:         bpm         ?? this.bpm,
        bitrate:     bitrate     ?? this.bitrate,
        fileFormat:  fileFormat  ?? this.fileFormat,
        isLiked:     isLiked     ?? this.isLiked,
      );
}

// ─── Sample Data ──────────────────────────────────────────────
const List<Track> kSampleTracks = [
  Track(
    id: '1',
    title: 'Neon Cascade',
    artist: 'Synth Collective',
    duration: Duration(minutes: 4, seconds: 23),
    source: TrackSource.local,
    genre: TrackGenre.synthwave,
    fileFormat: 'FLAC',
    bitrate: 1411,
    isLiked: true,
  ),
  Track(
    id: '2',
    title: 'Pulse Protocol',
    artist: 'Circuit Wave',
    duration: Duration(minutes: 3, seconds: 47),
    source: TrackSource.spotify,
    genre: TrackGenre.electronic,
    isLiked: false,
  ),
  Track(
    id: '3',
    title: 'Void Drift',
    artist: 'Ambient Archive',
    duration: Duration(minutes: 6, seconds: 12),
    source: TrackSource.local,
    genre: TrackGenre.ambient,
    fileFormat: 'ALAC',
    bitrate: 1024,
    isLiked: true,
  ),
  Track(
    id: '4',
    title: 'Break Core',
    artist: 'Neurofunk Inc.',
    duration: Duration(minutes: 5, seconds: 5),
    source: TrackSource.youtube,
    genre: TrackGenre.dnb,
    isLiked: false,
  ),
  Track(
    id: '5',
    title: 'Glitch Garden',
    artist: 'Error 404',
    duration: Duration(minutes: 3, seconds: 58),
    source: TrackSource.local,
    genre: TrackGenre.glitch,
    fileFormat: 'MP3',
    bitrate: 320,
    isLiked: false,
  ),
];
