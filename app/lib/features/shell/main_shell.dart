import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/app_models.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import '../widgets/mini_player.dart';
import '../widgets/permission_prompt_sheet.dart';

/// Clean 5-tab navigation shell (Home, Videos, Music, Library, Settings).
/// Handles notification media control callbacks, lifecycle video pausing,
/// first-launch permission popup, and automatic media refresh on resume.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with WidgetsBindingObserver {
  static const _seenPromptKey = 'vid4_seen_permission_sheet_v1';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _registerNotificationActions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoScanIfNeeded(isLaunch: true);
    });
  }

  void _registerNotificationActions() {
    ref.read(nativeMediaBridgeProvider).setMediaActionHandler((action, mediaKind, positionMs) {
      if (mediaKind == 'video') {
        final v = ref.read(videoPlaybackProvider.notifier);
        switch (action) {
          case 'play':
            v.play();
          case 'pause':
            v.pause();
          case 'toggle':
            v.playOrPause();
          case 'next':
            v.next();
          case 'previous':
            v.previous();
          case 'seek':
            if (positionMs != null) v.seek(Duration(milliseconds: positionMs));
          case 'stop':
            v.stopAndClose();
        }
      } else {
        final a = ref.read(audioPlaybackProvider.notifier);
        switch (action) {
          case 'play':
            a.play();
          case 'pause':
            a.pause();
          case 'toggle':
            a.playOrPause();
          case 'next':
            a.next();
          case 'previous':
            a.previous();
          case 'seek':
            if (positionMs != null) a.seek(Duration(milliseconds: positionMs));
          case 'stop':
            a.stop();
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _autoScanIfNeeded(isLaunch: false);
    } else if (state == AppLifecycleState.paused) {
      final video = ref.read(videoPlaybackProvider);
      final bgMode = ref.read(appPreferencesProvider).videoBackgroundMode;
      if (video.hasMedia && video.isPlaying) {
        if (bgMode == VideoBackgroundMode.backgroundAudio || video.audioOnlyMode) {
          ref.read(videoPlaybackProvider.notifier).syncBackgroundNotification(forceShow: true);
        } else {
          ref.read(videoPlaybackProvider.notifier).pause();
        }
      }
    }
  }

  Future<void> _autoScanIfNeeded({required bool isLaunch}) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final prefsState = ref.read(appPreferencesProvider);
    final ctrl = ref.read(scanControllerProvider.notifier);
    await ctrl.refreshPermission();
    final perm = ref.read(scanControllerProvider).permission;

    if (perm.hasVideoAccess || perm.hasAudioAccess || perm.hasAllFilesAccess) {
      if (isLaunch && !prefsState.autoScanOnLaunch) return;
      await ctrl.scan(promptPermission: false);
      return;
    }

    if (isLaunch && mounted) {
      if (ref.read(externalLaunchActiveProvider)) return;
      final currentPath = GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
      if (currentPath == '/video-player' || currentPath == '/audio-player') return;
      final sp = await SharedPreferences.getInstance();
      final seen = sp.getBool(_seenPromptKey) ?? false;
      if (!seen && mounted) {
        if (ref.read(externalLaunchActiveProvider)) return;
        final routeNow = GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
        if (routeNow == '/video-player' || routeNow == '/audio-player') return;
        await sp.setBool(_seenPromptKey, true);
        // Wait for the /splash -> /home transition to finish before presenting the sheet.
        await Future<void>.delayed(const Duration(milliseconds: 420));
        if (!mounted || ref.read(externalLaunchActiveProvider)) return;
        final routeAfter = GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
        if (routeAfter == '/video-player' || routeAfter == '/audio-player') return;
        await PermissionPromptSheet.show(context);
      }
    }
  }

  int get _selectedIndex {
    final loc = widget.location;
    if (loc.startsWith('/videos')) return 1;
    if (loc.startsWith('/music')) return 2;
    if (loc.startsWith('/library') || loc.startsWith('/folders') || loc.startsWith('/playlists')) return 3;
    if (loc.startsWith('/settings')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    const destinations = [
      (path: '/home', icon: Icons.home_outlined, selected: Icons.home_rounded, label: 'Home'),
      (path: '/videos', icon: Icons.play_arrow_outlined, selected: Icons.play_arrow_rounded, label: 'Videos'),
      (path: '/music', icon: Icons.music_note_outlined, selected: Icons.music_note_rounded, label: 'Music'),
      (path: '/library', icon: Icons.folder_outlined, selected: Icons.folder_rounded, label: 'Library'),
      (path: '/settings', icon: Icons.settings_outlined, selected: Icons.settings_rounded, label: 'Settings'),
    ];

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeIdx = _selectedIndex;

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: widget.child),
          const MiniPlayer(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0A0A0D) : scheme.surface,
          border: Border(
            top: BorderSide(
              color: scheme.outline.withValues(alpha: isDark ? 0.55 : 0.8),
              width: 0.8,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 62),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    Expanded(
                      child: _NavTabButton(
                        icon: destinations[i].icon,
                        selectedIcon: destinations[i].selected,
                        label: destinations[i].label,
                        selected: activeIdx == i,
                        onTap: () {
                          if (activeIdx != i) context.go(destinations[i].path);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = Theme.of(context).colorScheme.onSurfaceVariant;
    final color = selected ? AppTheme.accent : inactiveColor;
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? selectedIcon : icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
