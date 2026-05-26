import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:audio_session/audio_session.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/theme/colors.dart';
import '../../core/services/media_scanner_service.dart';
import '../../core/services/youtube_service.dart';
import '../../core/services/spotify_service.dart';
import '../../shared/models/track.dart';

// ═══════════════════════════════════════════════════════════════
// PLAYER STATE
// Mirrors PlayerStore from design doc (§12.3)
// ═══════════════════════════════════════════════════════════════

enum PlayerRepeatMode { off, one, all }

class PlayerState {
  const PlayerState({
    this.currentTrack,
    this.queue = const [],
    this.isPlaying = false,
    this.progress = 0.0,
    this.currentTime = Duration.zero,
    this.volume = 0.8,
    this.shuffle = false,
    this.repeat = PlayerRepeatMode.off,
    this.eqValues = const [0.0, 0.0, 0.0, 0.0, 0.0],
    this.showEq = false,
    this.likedIds = const {},
    this.trackColors = TrackColors.defaultColors,
    this.sleepTimerDuration,
    this.sleepTimerActive = false,
  });

  final Track? currentTrack;
  final List<Track> queue;
  final bool isPlaying;
  final double progress;          // 0.0 – 1.0
  final Duration currentTime;
  final double volume;            // 0.0 – 1.0
  final bool shuffle;
  final PlayerRepeatMode repeat;
  final List<double> eqValues;    // 5 bands, ±6 dB each
  final bool showEq;
  final Set<String> likedIds;
  final TrackColors trackColors;
  final Duration? sleepTimerDuration;
  final bool sleepTimerActive;

  bool get hasTrack => currentTrack != null;

  PlayerState copyWith({
    Track? currentTrack,
    List<Track>? queue,
    bool? isPlaying,
    double? progress,
    Duration? currentTime,
    double? volume,
    bool? shuffle,
    PlayerRepeatMode? repeat,
    List<double>? eqValues,
    bool? showEq,
    Set<String>? likedIds,
    TrackColors? trackColors,
    Duration? sleepTimerDuration,
    bool? sleepTimerActive,
    bool clearTrack = false,
    bool clearSleepTimer = false,
  }) =>
      PlayerState(
        currentTrack: clearTrack ? null : currentTrack ?? this.currentTrack,
        queue:        queue        ?? this.queue,
        isPlaying:    isPlaying    ?? this.isPlaying,
        progress:     progress     ?? this.progress,
        currentTime:  currentTime  ?? this.currentTime,
        volume:       volume       ?? this.volume,
        shuffle:      shuffle      ?? this.shuffle,
        repeat:       repeat       ?? this.repeat,
        eqValues:     eqValues     ?? this.eqValues,
        showEq:       showEq       ?? this.showEq,
        likedIds:     likedIds     ?? this.likedIds,
        trackColors:  trackColors  ?? this.trackColors,
        sleepTimerDuration: clearSleepTimer ? null : sleepTimerDuration ?? this.sleepTimerDuration,
        sleepTimerActive:  sleepTimerActive  ?? this.sleepTimerActive,
      );
}

// ═══════════════════════════════════════════════════════════════
// PLAYER NOTIFIER
// ═══════════════════════════════════════════════════════════════

class PlayerNotifier extends StateNotifier<PlayerState> {
  final Ref _ref;
  late final AudioPlayer _player;
  final ConcatenatingAudioSource _playlist = ConcatenatingAudioSource(children: []);
  AndroidEqualizer? _androidEqualizer;
  Timer? _sleepTimer;
  Timer? _positionPersistTimer;

  static const _persistenceBox = 'player_persistence';

  PlayerNotifier(this._ref) : super(const PlayerState()) {
    _init();
  }

  Future<void> _init() async {
    // 1. Setup Equalizer
    _androidEqualizer = AndroidEqualizer();

    // 2. Initialize AudioPlayer
    _player = AudioPlayer(
      audioPipeline: AudioPipeline(
        androidAudioEffects: [
          _androidEqualizer!,
        ],
      ),
    );

    // 3. Configure Audio Session
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    session.becomingNoisyEventStream.listen((_) => pause());
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(state.volume * 0.5);
            break;
          case AudioInterruptionType.pause:
          case AudioInterruptionType.unknown:
            pause();
            break;
        }
      } else {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(state.volume);
            break;
          case AudioInterruptionType.pause:
            if (state.isPlaying) resume();
            break;
          case AudioInterruptionType.unknown:
            break;
        }
      }
    });

    // 4. Bind streams
    _player.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
      _persistPlayerState();
    });

    _player.positionStream.listen((position) {
      final total = state.currentTrack?.duration ?? Duration.zero;
      final progress = total.inMilliseconds > 0
          ? position.inMilliseconds / total.inMilliseconds
          : 0.0;
      state = state.copyWith(
        currentTime: position,
        progress: progress.clamp(0.0, 1.0),
      );
    });

    _player.currentIndexStream.listen((index) async {
      if (index != null && index >= 0 && index < state.queue.length) {
        var track = state.queue[index];

        if (track.source == TrackSource.youtube && (track.streamUrl == null || track.streamUrl!.isEmpty)) {
          final resolvedTrack = await _resolveTrackStream(track);
          final updatedQueue = List<Track>.from(state.queue);
          updatedQueue[index] = resolvedTrack;
          state = state.copyWith(queue: updatedQueue, currentTrack: resolvedTrack);

          final newSource = _createAudioSource(resolvedTrack);
          await _playlist.insert(index, newSource);
          await _playlist.removeAt(index + 1);

          track = resolvedTrack;
        } else {
          state = state.copyWith(currentTrack: track);
        }

        _updateTrackColors(track);
        _persistPlayerState();
      }
    });

    // 5. Initialize Equalizer
    await _initEqualizer();

    // 6. Initialize volume
    await _player.setVolume(state.volume);

    // 7. Load persisted state or fallback to default sample tracks
    await _loadPersistedState();

    // 8. Start periodic position persisting (every 5 seconds) to avoid high disk write overhead
    _positionPersistTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (state.isPlaying) {
        _persistPlayerState();
      }
    });
  }

  Future<void> _loadPersistedState() async {
    try {
      final box = await Hive.openBox(_persistenceBox);
      final rawQueue = box.get('queue') as List?;
      final currentTrackId = box.get('currentTrackId') as String?;
      final savedTimeMs = box.get('currentTimeMs') as int?;
      final savedVolume = box.get('volume') as double?;
      final savedShuffle = box.get('shuffle') as bool?;
      final savedRepeatStr = box.get('repeat') as String?;
      final savedEq = box.get('eqValues') as List?;
      final savedLikes = box.get('likedIds') as List?;

      List<Track> queue = kSampleTracks;
      if (rawQueue != null && rawQueue.isNotEmpty) {
        queue = rawQueue.map((item) => Track.fromJson(Map<String, dynamic>.from(item as Map))).toList();
      }

      int initialIndex = 0;
      if (currentTrackId != null) {
        final idx = queue.indexWhere((t) => t.id == currentTrackId);
        if (idx != -1) {
          initialIndex = idx;
        }
      }

      await setQueue(queue, initialIndex: initialIndex);

      if (savedTimeMs != null && savedTimeMs > 0) {
        await _player.seek(Duration(milliseconds: savedTimeMs));
      }
      if (savedVolume != null) {
        setVolume(savedVolume);
      }
      if (savedShuffle != null && savedShuffle != state.shuffle) {
        toggleShuffle();
      }
      if (savedRepeatStr != null) {
        final mode = PlayerRepeatMode.values.byName(savedRepeatStr);
        if (mode != state.repeat) {
          while (state.repeat != mode) {
            cycleRepeat();
          }
        }
      }
      if (savedEq != null) {
        final bands = List<double>.from(savedEq.map((e) => e as double));
        state = state.copyWith(eqValues: bands);
        await _initEqualizer();
      }
      if (savedLikes != null) {
        state = state.copyWith(likedIds: Set<String>.from(savedLikes.map((e) => e as String)));
      }
    } catch (e) {
      debugPrint('Failed to load persisted player state: $e');
      await setQueue(kSampleTracks, initialIndex: 0);
    }
  }

  Future<void> _persistPlayerState() async {
    try {
      final box = await Hive.openBox(_persistenceBox);
      final jsonQueue = state.queue.map((t) => t.toJson()).toList();
      await box.put('queue', jsonQueue);
      
      final currentTrackId = state.currentTrack?.id;
      if (currentTrackId != null) {
        await box.put('currentTrackId', currentTrackId);
      }
      
      await box.put('currentTimeMs', state.currentTime.inMilliseconds);
      await box.put('volume', state.volume);
      await box.put('shuffle', state.shuffle);
      await box.put('repeat', state.repeat.name);
      await box.put('eqValues', state.eqValues);
      await box.put('likedIds', state.likedIds.toList());
    } catch (e) {
      debugPrint('Failed to persist player state: $e');
    }
  }

  Future<void> _initEqualizer() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _androidEqualizer!.setEnabled(true);
        final params = await _androidEqualizer!.parameters;
        final bands = params.bands;
        for (int i = 0; i < bands.length && i < state.eqValues.length; i++) {
          await bands[i].setGain(state.eqValues[i]);
        }
      }
    } catch (e) {
      debugPrint('Equalizer failed to initialize: $e');
    }
  }

  String _getPlayableUrl(Track track) {
    if (track.source == TrackSource.local && track.localPath != null) {
      return track.localPath!;
    }
    if (track.streamUrl != null) {
      return track.streamUrl!;
    }
    switch (track.id) {
      case '1':
        return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
      case '2':
        return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3';
      case '3':
        return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3';
      case '4':
        return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3';
      case '5':
        return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3';
      default:
        return 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
    }
  }

  AudioSource _createAudioSource(Track track) {
    final url = _getPlayableUrl(track);
    final isLocalFile = track.source == TrackSource.local && track.localPath != null;

    final mediaItem = MediaItem(
      id: track.id,
      album: track.albumTitle ?? 'Single',
      title: track.title,
      artist: track.artist,
      duration: track.duration,
      artUri: (track.artworkUrl != null && track.artworkUrl!.startsWith('http'))
          ? Uri.parse(track.artworkUrl!)
          : null,
    );

    return AudioSource.uri(
      isLocalFile ? Uri.file(url) : Uri.parse(url),
      tag: mediaItem,
    );
  }

  Future<void> setQueue(List<Track> tracks, {int initialIndex = 0}) async {
    state = state.copyWith(queue: tracks);
    
    final sources = tracks.map((t) => _createAudioSource(t)).toList();
    await _playlist.clear();
    await _playlist.addAll(sources);

    if (tracks.isNotEmpty) {
      final safeIndex = initialIndex.clamp(0, tracks.length - 1);
      await _player.setAudioSource(_playlist, initialIndex: safeIndex);
      state = state.copyWith(currentTrack: tracks[safeIndex]);
    }
    _persistPlayerState();
  }

  Future<void> scanLocalTracks() async {
    final scanned = await _ref.read(mediaScannerProvider).scanLocalTracks();
    if (scanned.isNotEmpty) {
      final Map<String, Track> uniqueTracks = {};
      for (final t in kSampleTracks) {
        uniqueTracks[t.id] = t;
      }
      for (final t in scanned) {
        uniqueTracks[t.id] = t;
      }
      final newQueue = uniqueTracks.values.toList();
      final currentTrackId = state.currentTrack?.id;
      final newIndex = currentTrackId != null
          ? newQueue.indexWhere((t) => t.id == currentTrackId)
          : 0;
      await setQueue(newQueue, initialIndex: newIndex >= 0 ? newIndex : 0);
    }
  }

  Future<Track> _resolveTrackStream(Track track) async {
    if (track.source == TrackSource.youtube && (track.streamUrl == null || track.streamUrl!.isEmpty)) {
      final videoId = track.id.replaceAll('youtube_', '');
      final streamUrl = await _ref.read(youtubeServiceProvider).getAudioStreamUrl(videoId);
      if (streamUrl != null) {
        return track.copyWith(streamUrl: streamUrl);
      }
    }
    return track;
  }

  void play(Track track) async {
    final resolved = await _resolveTrackStream(track);
    final idx = state.queue.indexWhere((t) => t.id == resolved.id);
    if (idx != -1) {
      final updatedQueue = List<Track>.from(state.queue);
      updatedQueue[idx] = resolved;
      await setQueue(updatedQueue, initialIndex: idx);
      _player.play();
    } else {
      final updatedQueue = [...state.queue, resolved];
      await setQueue(updatedQueue, initialIndex: updatedQueue.length - 1);
      _player.play();
    }
  }

  void togglePlayPause() {
    if (_player.playing) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  void pause() => _player.pause();
  void resume() => _player.play();

  void next() {
    if (_player.hasNext) {
      _player.seekToNext();
    } else if (state.repeat == PlayerRepeatMode.all && state.queue.isNotEmpty) {
      _player.seek(Duration.zero, index: 0);
    }
  }

  void previous() {
    if (_player.position.inSeconds > 3) {
      _player.seek(Duration.zero);
    } else if (_player.hasPrevious) {
      _player.seekToPrevious();
    } else if (state.repeat == PlayerRepeatMode.all && state.queue.isNotEmpty) {
      _player.seek(Duration.zero, index: state.queue.length - 1);
    }
  }

  void seek(double progress) {
    final total = state.currentTrack?.duration ?? Duration.zero;
    final target = total * progress;
    _player.seek(target);
    _persistPlayerState();
  }

  void setVolume(double volume) {
    final v = volume.clamp(0.0, 1.0);
    state = state.copyWith(volume: v);
    _player.setVolume(v);
    _persistPlayerState();
  }

  void toggleShuffle() {
    final newShuffle = !state.shuffle;
    state = state.copyWith(shuffle: newShuffle);
    _player.setShuffleModeEnabled(newShuffle);
    _persistPlayerState();
  }

  void cycleRepeat() {
    final nextMode = switch (state.repeat) {
      PlayerRepeatMode.off => PlayerRepeatMode.all,
      PlayerRepeatMode.all => PlayerRepeatMode.one,
      PlayerRepeatMode.one => PlayerRepeatMode.off,
    };
    state = state.copyWith(repeat: nextMode);

    final loopMode = switch (nextMode) {
      PlayerRepeatMode.off => LoopMode.off,
      PlayerRepeatMode.all => LoopMode.all,
      PlayerRepeatMode.one => LoopMode.one,
    };
    _player.setLoopMode(loopMode);
    _persistPlayerState();
  }

  void toggleLike(String trackId) {
    final updated = Set<String>.from(state.likedIds);
    if (updated.contains(trackId)) {
      updated.remove(trackId);
    } else {
      updated.add(trackId);
    }
    state = state.copyWith(likedIds: updated);
    _persistPlayerState();
  }

  void setEqBand(int band, double value) async {
    final bands = List<double>.from(state.eqValues);
    bands[band] = value.clamp(-6.0, 6.0);
    state = state.copyWith(eqValues: bands);

    try {
      if (defaultTargetPlatform == TargetPlatform.android && _androidEqualizer != null) {
        final params = await _androidEqualizer!.parameters;
        final eqBands = params.bands;
        if (band < eqBands.length) {
          await eqBands[band].setGain(value);
        }
      }
    } catch (e) {
      debugPrint('Failed to set equalizer band: $e');
    }
    _persistPlayerState();
  }

  void toggleEq() {
    state = state.copyWith(showEq: !state.showEq);
    _persistPlayerState();
  }

  void setProgress(double progress) {
    seek(progress);
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    if (duration == null) {
      state = state.copyWith(clearSleepTimer: true, sleepTimerActive: false);
      return;
    }

    state = state.copyWith(sleepTimerDuration: duration, sleepTimerActive: true);
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.sleepTimerDuration == null) {
        timer.cancel();
        return;
      }
      final remaining = state.sleepTimerDuration! - const Duration(seconds: 1);
      if (remaining.inSeconds <= 0) {
        pause();
        state = state.copyWith(clearSleepTimer: true, sleepTimerActive: false);
        timer.cancel();
      } else {
        state = state.copyWith(sleepTimerDuration: remaining);
      }
    });
  }

  Future<void> syncSpotifyTracks() async {
    final spotifyTracks = await _ref.read(spotifyServiceProvider).fetchLikedSongs();
    if (spotifyTracks.isNotEmpty) {
      final Map<String, Track> uniqueTracks = {};
      for (final t in state.queue) {
        uniqueTracks[t.id] = t;
      }
      for (final t in spotifyTracks) {
        uniqueTracks[t.id] = t;
      }
      final newQueue = uniqueTracks.values.toList();
      final currentTrackId = state.currentTrack?.id;
      final newIndex = currentTrackId != null
          ? newQueue.indexWhere((t) => t.id == currentTrackId)
          : 0;
      await setQueue(newQueue, initialIndex: newIndex >= 0 ? newIndex : 0);
    }
  }

  Future<void> _updateTrackColors(Track track) async {
    TrackColors colors = track.colors;

    try {
      if (track.source == TrackSource.local) {
        final songId = int.tryParse(track.id);
        if (songId != null) {
          final artworkBytes = await OnAudioQuery().queryArtwork(
            songId,
            ArtworkType.AUDIO,
            format: ArtworkFormat.JPEG,
            size: 200,
          );
          if (artworkBytes != null && artworkBytes.isNotEmpty) {
            final imageProvider = MemoryImage(artworkBytes);
            final palette = await PaletteGenerator.fromImageProvider(imageProvider);
            final mainColor = palette.dominantColor?.color ?? colors.color;
            final accentColor = palette.vibrantColor?.color ??
                                palette.lightVibrantColor?.color ??
                                palette.darkVibrantColor?.color ??
                                mainColor.withValues(alpha: 0.8);
            colors = TrackColors(color: mainColor, accent: accentColor);
          }
        }
      } else if (track.artworkUrl != null && track.artworkUrl!.startsWith('http')) {
        final imageProvider = CachedNetworkImageProvider(track.artworkUrl!);
        final palette = await PaletteGenerator.fromImageProvider(imageProvider);
        final mainColor = palette.dominantColor?.color ?? colors.color;
        final accentColor = palette.vibrantColor?.color ??
                            palette.lightVibrantColor?.color ??
                            palette.darkVibrantColor?.color ??
                            mainColor.withValues(alpha: 0.8);
        colors = TrackColors(color: mainColor, accent: accentColor);
      }
    } catch (e) {
      debugPrint('Failed to extract album art colors: $e');
    }

    state = state.copyWith(trackColors: colors);
  }

  @override
  void dispose() {
    _player.dispose();
    _sleepTimer?.cancel();
    _positionPersistTimer?.cancel();
    super.dispose();
  }
}

// ── Providers ─────────────────────────────────────────────────

final playerProvider = StateNotifierProvider<PlayerNotifier, PlayerState>(
  (ref) => PlayerNotifier(ref),
);

// Convenience selectors
final currentTrackProvider = Provider<Track?>(
  (ref) => ref.watch(playerProvider).currentTrack,
);

final isPlayingProvider = Provider<bool>(
  (ref) => ref.watch(playerProvider).isPlaying,
);

final trackColorsProvider = Provider<TrackColors>(
  (ref) => ref.watch(playerProvider).trackColors,
);
