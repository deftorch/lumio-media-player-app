import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/track.dart';

class SpotifyService {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final Dio _dio = Dio();

  static const String _clientId = 'YOUR_SPOTIFY_CLIENT_ID';
  static const String _redirectUrl = 'lumio://callback';
  static const String _authEndpoint = 'https://accounts.spotify.com/authorize';
  static const String _tokenEndpoint = 'https://accounts.spotify.com/api/token';
  static const List<String> _scopes = [
    'user-library-read',
    'playlist-read-private',
    'user-read-playback-state',
    'user-modify-playback-state',
  ];

  static const String _tokenKey = 'spotify_access_token';
  static const String _refreshKey = 'spotify_refresh_token';
  static const String _expiryKey = 'spotify_token_expiry';

  Future<bool> login() async {
    try {
      final AuthorizationTokenResponse? result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          serviceConfiguration: const AuthorizationServiceConfiguration(
            authorizationEndpoint: _authEndpoint,
            tokenEndpoint: _tokenEndpoint,
          ),
          scopes: _scopes,
        ),
      );

      if (result != null && result.accessToken != null) {
        await _secureStorage.write(key: _tokenKey, value: result.accessToken);
        if (result.refreshToken != null) {
          await _secureStorage.write(key: _refreshKey, value: result.refreshToken);
        }
        final expiry = DateTime.now().add(Duration(seconds: result.accessTokenExpirationDateTime != null
            ? result.accessTokenExpirationDateTime!.difference(DateTime.now()).inSeconds
            : 3600));
        await _secureStorage.write(key: _expiryKey, value: expiry.toIso8601String());
        return true;
      }
    } catch (e) {
      debugPrint('Spotify Login failed: $e');
    }
    return false;
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _refreshKey);
    await _secureStorage.delete(key: _expiryKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.read(key: _tokenKey);
    return token != null;
  }

  Future<String?> getValidToken() async {
    final token = await _secureStorage.read(key: _tokenKey);
    final refresh = await _secureStorage.read(key: _refreshKey);
    final expiryStr = await _secureStorage.read(key: _expiryKey);

    if (token == null) return null;

    if (expiryStr != null) {
      final expiry = DateTime.parse(expiryStr);
      if (DateTime.now().isBefore(expiry)) {
        return token;
      }
    }

    if (refresh != null) {
      try {
        final TokenResponse? result = await _appAuth.token(
          TokenRequest(
            _clientId,
            _redirectUrl,
            serviceConfiguration: const AuthorizationServiceConfiguration(
              authorizationEndpoint: _authEndpoint,
              tokenEndpoint: _tokenEndpoint,
            ),
            refreshToken: refresh,
            scopes: _scopes,
          ),
        );

        if (result != null && result.accessToken != null) {
          await _secureStorage.write(key: _tokenKey, value: result.accessToken);
          if (result.refreshToken != null) {
            await _secureStorage.write(key: _refreshKey, value: result.refreshToken);
          }
          final expiry = DateTime.now().add(const Duration(seconds: 3600));
          await _secureStorage.write(key: _expiryKey, value: expiry.toIso8601String());
          return result.accessToken;
        }
      } catch (e) {
        debugPrint('Spotify Token refresh failed: $e');
      }
    }
    return null;
  }

  Future<List<Track>> fetchLikedSongs() async {
    final token = await getValidToken();
    if (token == null) return [];

    try {
      final response = await _dio.get(
        'https://api.spotify.com/v1/me/tracks',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final items = response.data['items'] as List?;
      if (items == null) return [];

      return items.map((item) {
        final t = item['track'];
        final album = t['album'];
        final artists = t['artists'] as List;
        final artistName = artists.map((a) => a['name']).join(', ');

        return Track(
          id: 'spotify_${t['id']}',
          title: t['name'] as String,
          artist: artistName,
          duration: Duration(milliseconds: t['duration_ms'] as int),
          source: TrackSource.spotify,
          albumTitle: album['name'] as String?,
          artworkUrl: (album['images'] as List).isNotEmpty
              ? album['images'][0]['url'] as String?
              : null,
          streamUrl: t['preview_url'] as String?,
          genre: TrackGenre.electronic,
        );
      }).toList();
    } catch (e) {
      debugPrint('Spotify fetchLikedSongs failed: $e');
      return [];
    }
  }

  Future<List<Track>> searchTracks(String query) async {
    final token = await getValidToken();
    if (token == null) return [];

    try {
      final response = await _dio.get(
        'https://api.spotify.com/v1/search',
        queryParameters: {'q': query, 'type': 'track', 'limit': 20},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final tracks = response.data['tracks']['items'] as List?;
      if (tracks == null) return [];

      return tracks.map((t) {
        final album = t['album'];
        final artists = t['artists'] as List;
        final artistName = artists.map((a) => a['name']).join(', ');

        return Track(
          id: 'spotify_${t['id']}',
          title: t['name'] as String,
          artist: artistName,
          duration: Duration(milliseconds: t['duration_ms'] as int),
          source: TrackSource.spotify,
          albumTitle: album['name'] as String?,
          artworkUrl: (album['images'] as List).isNotEmpty
              ? album['images'][0]['url'] as String?
              : null,
          streamUrl: t['preview_url'] as String?,
          genre: TrackGenre.synthwave,
        );
      }).toList();
    } catch (e) {
      debugPrint('Spotify searchTracks failed: $e');
      return [];
    }
  }
}

// ── Providers ─────────────────────────────────────────────────

final spotifyServiceProvider = Provider<SpotifyService>((ref) => SpotifyService());
