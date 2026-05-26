import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/colors.dart';
import '../core/services/spotify_service.dart';
import '../features/now_playing/now_playing_screen.dart';
import '../features/now_playing/player_provider.dart';
import '../features/library/library_screen.dart';
import '../features/video/video_screen.dart';
import '../shared/widgets/bottom_nav_bar.dart';

// ═══════════════════════════════════════════════════════════════
// APP SHELL
// Hosts the bottom nav + all 5 tab screens
// ═══════════════════════════════════════════════════════════════

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _currentIndex = 0;

  final _screens = [
    const NowPlayingScreen(),
    const VideoScreen(),
    const LibraryScreen(),
    const _PlaceholderScreen(label: 'PLAYLIST', icon: Icons.queue_music_rounded),
    const _PlaceholderScreen(label: 'MORE', icon: Icons.more_horiz_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(trackColorsProvider);

    return Scaffold(
      backgroundColor: LumioColors.bgDeep,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: LumioBottomNavBar(
        currentIndex: _currentIndex,
        trackColor: colors.color,
        onTap: (i) {
          if (i == 4) {
            // MORE → open bottom sheet instead of navigating
            _showMoreSheet(context, colors.color, ref);
            return;
          }
          setState(() => _currentIndex = i);
        },
      ),
    );
  }

  void _showMoreSheet(BuildContext context, Color trackColor, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _MoreBottomSheet(trackColor: trackColor, ref: ref),
    );
  }
}

// ── More Bottom Sheet ─────────────────────────────────────────

class _MoreBottomSheet extends StatelessWidget {
  const _MoreBottomSheet({required this.trackColor, required this.ref});
  final Color trackColor;
  final WidgetRef ref;

  static const _items = [
    (Icons.headphones_rounded,     'Spotify',    'Playlists, Liked Songs, Recent'),
    (Icons.play_circle_outlined,   'YouTube',    'Videos, Music, History'),
    (Icons.timer_rounded,          'Sleep Timer', 'Automatically pause playback'),
    (Icons.download_rounded,       'Downloads',  'Offline files'),
    (Icons.settings_rounded,       'Settings',   'App preferences'),
    (Icons.person_rounded,         'Profile',    'Account & stats'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: LumioColors.bgMid,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: trackColor.withValues(alpha: 0.2), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 3,
            decoration: BoxDecoration(
              color: LumioColors.textMuted,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ..._items.map((item) => ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: trackColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.$1, color: trackColor, size: 20),
                ),
                title: Text(
                  item.$2,
                  style: const TextStyle(
                    color: LumioColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  item.$3,
                  style: const TextStyle(
                    color: LumioColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: LumioColors.textTertiary),
                onTap: () async {
                  Navigator.pop(context);
                  if (item.$2 == 'Spotify') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Connecting to Spotify...')),
                    );
                    final success = await ref.read(spotifyServiceProvider).login();
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Connected to Spotify successfully!')),
                      );
                      await ref.read(playerProvider.notifier).syncSpotifyTracks();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Spotify connection failed.')),
                      );
                    }
                  } else if (item.$2 == 'Sleep Timer') {
                    _showSleepTimerDialog(context, ref);
                  }
                },
              )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showSleepTimerDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        final playerState = ref.watch(playerProvider);
        final remaining = playerState.sleepTimerDuration;
        final active = playerState.sleepTimerActive;

        String title = 'Sleep Timer';
        if (active && remaining != null) {
          final m = remaining.inMinutes;
          final s = remaining.inSeconds % 60;
          title = 'Sleep Timer (${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')} remaining)';
        }

        return AlertDialog(
          backgroundColor: LumioColors.bgMid,
          title: Text(title, style: const TextStyle(color: LumioColors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _timerOption(context, ref, 'Turn Off', null),
              _timerOption(context, ref, '5 minutes', const Duration(minutes: 5)),
              _timerOption(context, ref, '15 minutes', const Duration(minutes: 15)),
              _timerOption(context, ref, '30 minutes', const Duration(minutes: 30)),
              _timerOption(context, ref, '60 minutes', const Duration(minutes: 60)),
            ],
          ),
        );
      },
    );
  }

  Widget _timerOption(BuildContext context, WidgetRef ref, String label, Duration? duration) {
    return ListTile(
      title: Text(label, style: const TextStyle(color: LumioColors.textPrimary)),
      onTap: () {
        ref.read(playerProvider.notifier).setSleepTimer(duration);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(duration == null ? 'Sleep Timer turned off' : 'Sleep Timer set for $label'),
          ),
        );
      },
    );
  }
}

// ── Placeholder for unimplemented screens ─────────────────────

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LumioColors.bgDeep,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: LumioColors.textTertiary, size: 64),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Orbitron',
                color: LumioColors.textTertiary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Coming soon',
              style: TextStyle(
                color: LumioColors.textMuted,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
