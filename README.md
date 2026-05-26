# 🎵 Lumio — Flutter

> *"Feel the sound. See the light."*

Futuristic mobile media player dibangun dengan **Flutter**. Implementasi dari [LUMIO_DESIGN_DOCUMENT.md].

---

## Tech Stack Flutter

| Kategori | Package | Setara di Design Doc |
|---|---|---|
| State Management | **flutter_riverpod** | Zustand |
| Audio Playback | **just_audio** + **just_audio_background** | react-native-track-player |
| Navigation | **go_router** | React Navigation v7 |
| Animation | **flutter_animate** | Reanimated 3 |
| Storage | **hive_flutter** | MMKV |
| Auth | **flutter_appauth** | react-native-app-auth |
| Color extract | **palette_generator** | Baru (Flutter-native) |
| Network | **dio** + **retrofit** | Axios + React Query |

---

## Struktur Folder

```
lumio/
├── lib/
│   ├── main.dart                    ← Entry point
│   ├── app/
│   │   └── app_shell.dart           ← Bottom nav + tab routing
│   ├── core/
│   │   └── theme/
│   │       ├── colors.dart          ← LumioColors + TrackColors
│   │       ├── typography.dart      ← Orbitron + Syne styles
│   │       ├── spacing.dart         ← 4px-base spacing + radius
│   │       ├── effects.dart         ← Glow/shadow system
│   │       └── theme.dart           ← ThemeData
│   ├── features/
│   │   ├── now_playing/
│   │   │   ├── now_playing_screen.dart
│   │   │   ├── player_provider.dart  ← Riverpod StateNotifier
│   │   │   └── widgets/
│   │   │       ├── eq_panel.dart
│   │   │       └── player_controls.dart
│   │   ├── library/
│   │   │   └── library_screen.dart
│   │   ├── playlist/
│   │   ├── spotify/
│   │   ├── youtube/
│   │   └── profile/
│   └── shared/
│       ├── models/
│       │   └── track.dart           ← Unified Track model
│       └── widgets/
│           ├── aurora_background.dart      ← §7.2
│           ├── particle_system.dart        ← §7.1
│           ├── generative_album_art.dart   ← §7.4
│           ├── waveform_visualizer.dart    ← §7.3
│           └── bottom_nav_bar.dart         ← §8.1
├── android/
│   └── app/src/main/AndroidManifest.xml
├── ios/
│   └── Runner/Info.plist
└── pubspec.yaml
```

---

## Setup

### 1. Prerequisites

```bash
flutter --version   # Butuh Flutter 3.22+
dart --version      # Butuh Dart 3.3+
```

### 2. Install dependencies

```bash
cd lumio
flutter pub get
```

### 3. Generate code (Riverpod, Freezed, Retrofit)

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Tambahkan font files

Download dari Google Fonts lalu taruh di `assets/fonts/`:
- `Orbitron-Regular.ttf`, `Orbitron-Bold.ttf`, `Orbitron-ExtraBold.ttf`, `Orbitron-Black.ttf`
- `Syne-Regular.ttf`, `Syne-Medium.ttf`, `Syne-SemiBold.ttf`, `Syne-Bold.ttf`

Atau gunakan `google_fonts` package (sudah included) — tidak perlu download manual, otomatis di-fetch saat runtime.

### 5. Jalankan

```bash
# Android
flutter run -d android

# iOS (perlu Mac + Xcode)
flutter run -d ios

# Preview di Chrome (partial, audio tidak berjalan)
flutter run -d chrome
```

---

## Spotify Integration

1. Buat app di [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)
2. Tambahkan `Redirect URI`: `lumio://callback`
3. Set environment variables:

```dart
// lib/core/constants/api_keys.dart  (jangan di-commit!)
const kSpotifyClientId     = 'YOUR_SPOTIFY_CLIENT_ID';
const kSpotifyClientSecret = 'YOUR_SPOTIFY_CLIENT_SECRET';
const kSpotifyRedirectUri  = 'lumio://callback';
```

4. Spotify SDK memerlukan **Spotify Premium** untuk playback

---

## YouTube Integration

1. Buat project di [Google Cloud Console](https://console.cloud.google.com/)
2. Enable **YouTube Data API v3**
3. Buat OAuth 2.0 credentials
4. Set client ID di konfigurasi

---

## Fitur yang Sudah Diimplementasi (Prototype)

- [x] Design System lengkap (colors, typography, spacing, effects)
- [x] Dynamic color theming per genre
- [x] Aurora background (animasi pulse)
- [x] Particle system (18 partikel floating)
- [x] Generative album art (orbs + conic border + spin)
- [x] Waveform visualizer (20 bar)
- [x] Now Playing screen lengkap
- [x] 5-band EQ panel (expandable)
- [x] Player controls (play/pause, prev, next, shuffle, repeat)
- [x] Progress bar + volume slider
- [x] Library screen dengan filter + search
- [x] Bottom navigation (5 tab + More bottom sheet)
- [x] Riverpod state management (PlayerState)
- [x] Track model (Local/Spotify/YouTube unified)

## Fitur yang Belum Diimplementasi

- [ ] just_audio integration (actual audio playback)
- [ ] Local file scanner (`on_audio_query`)
- [ ] Spotify SDK auth flow
- [ ] YouTube player
- [ ] Palette extraction dari album art (`palette_generator`)
- [ ] Hive persistence
- [ ] Background playback + lock screen controls
- [ ] Playlist screen
- [ ] Profile screen

---

## Design Reference

Semua implementasi mengacu pada `LUMIO_DESIGN_DOCUMENT.md`:
- **§5–6** → Design System (colors, typography, spacing)
- **§7** → Visual effects (particle, aurora, waveform, album art)
- **§8** → Navigation structure
- **§9** → Screen specs
- **§11** → Audio engine
- **§12** → Tech architecture (dikonversi dari React Native ke Flutter)
