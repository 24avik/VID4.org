import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/app_models.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import '../widgets/dynamic_island_sheet.dart';
import '../widgets/permission_prompt_sheet.dart';
import '../widgets/ui_kit.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> with WidgetsBindingObserver {
  bool _hasOverlayPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(scanControllerProvider.notifier).refreshPermission();
      _refreshOverlayPermission();
    });
  }

  Future<void> _refreshOverlayPermission() async {
    if (!Platform.isAndroid) return;
    final ok = await ref.read(nativeMediaBridgeProvider).hasOverlayPermission();
    if (mounted) {
      setState(() => _hasOverlayPermission = ok);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(scanControllerProvider.notifier).refreshPermission();
      _refreshOverlayPermission();
    }
  }

  Widget _statusText(String label, {required bool active}) {
    final cs = Theme.of(context).colorScheme;
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: active ? cs.onSurfaceVariant : AppTheme.accent,
      ),
    );
  }

  Future<void> _clearThumbCache() async {
    try {
      final dir = await getTemporaryDirectory();
      final cache = Directory('${dir.path}/vid4_thumbs');
      if (await cache.exists()) {
        await cache.delete(recursive: true);
      }
      await ref.read(mediaRepositoryProvider).clearAllThumbnails();
      ref.read(thumbnailServiceProvider).clearSessionCache();
      ref.read(resolvedThumbnailsProvider.notifier).clear();
      ref.read(libraryRevisionProvider.notifier).bump();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(milliseconds: 2200),
            content: Text('Thumbnail cache cleared'),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(milliseconds: 2600),
            content: Text('Could not clear cache'),
          ),
        );
    }
  }

  Future<void> _confirmClearHistory() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Playback History?'),
        content: const Text('This removes your watch and listen history from this device. Your media files are untouched.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(mediaRepositoryProvider).clearHistory();
      ref.read(libraryRevisionProvider.notifier).bump();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(milliseconds: 2200),
            content: Text('Playback history cleared'),
          ),
        );
    }
  }

  Future<void> _importBackupDialog() async {
    final ctrl = TextEditingController();
    final jsonText = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Backup'),
        content: SingleChildScrollView(
          child: TextField(
            controller: ctrl,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Paste exported backup JSON...',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Restore')),
        ],
      ),
    );
    if (jsonText == null || jsonText.trim().isEmpty) return;
    try {
      final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
      final count = await ref.read(backupServiceProvider).importSnapshot(decoded);
      ref.read(libraryRevisionProvider.notifier).bump();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(milliseconds: 2400),
            content: Text('Restored $count item(s)'),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(seconds: 3),
            content: Text('Invalid backup file: $e'),
          ),
        );
    }
  }

  Widget _badge(IconData icon, Color color) => IconBadge(
        icon: icon,
        color: color,
        size: 36,
        iconSize: 18,
        radius: 10,
      );

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final scanState = ref.watch(scanControllerProvider);
    final enh = ref.watch(videoEnhancementProvider);
    final dsp = ref.watch(audioDspProvider);
    final gestures = ref.watch(gestureSettingsProvider);
    final deletedCount = ref.watch(deletedItemsProvider).value?.length ?? 0;
    final perm = scanState.permission;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const MediaFlowAppBarTitle(title: 'Settings', logoSize: 28),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          _sectionTitle('STORAGE & PERMISSIONS'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: _badge(Icons.perm_media_outlined, AppTheme.brandRoseBright),
                  title: const Text('Media Permissions'),
                  subtitle: Text(
                    perm.hasCoreMediaAccess
                        ? 'Video & audio access enabled'
                        : (perm.isPartialAccess
                            ? 'Selected files only — tap to review'
                            : 'Manage video, audio and notifications'),
                  ),
                  trailing: _statusText(
                    perm.hasCoreMediaAccess
                        ? 'Allowed'
                        : (perm.isPartialAccess ? 'Limited' : 'Manage'),
                    active: perm.hasCoreMediaAccess,
                  ),
                  onTap: () => PermissionPromptSheet.show(context),
                ),
                if (perm.supportsNotificationRuntime) ...[
                  const Divider(height: 1, indent: 66),
                  ListTile(
                    leading: _badge(Icons.notifications_none_rounded, AppTheme.accent),
                    title: const Text('Playback Notifications'),
                    subtitle: Text(
                      perm.hasNotificationAccess
                          ? 'Background & lock-screen controls enabled'
                          : 'Allow for status bar controls',
                    ),
                    trailing: _statusText(
                      perm.hasNotificationAccess ? 'Allowed' : 'Allow',
                      active: perm.hasNotificationAccess,
                    ),
                    onTap: perm.hasNotificationAccess
                        ? () => ref.read(nativeMediaBridgeProvider).openAppSettings()
                        : () => ref
                            .read(scanControllerProvider.notifier)
                            .requestScopedPermission('notifications'),
                  ),
                ],
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(
                    perm.hasAllFilesAccess ? Icons.verified_user_rounded : Icons.folder_special_outlined,
                    AppTheme.accent,
                  ),
                  title: const Text('All Files Access'),
                  subtitle: Text(
                    perm.hasAllFilesAccess
                        ? 'Enabled for all accessible folders'
                        : 'Optional · MKV, SD card & chat folders',
                  ),
                  trailing: _statusText(
                    perm.hasAllFilesAccess ? 'On' : 'Set up',
                    active: true,
                  ),
                  onTap: () => ref.read(mediaScannerServiceProvider).openAllFilesAccessSettings(),
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.cleaning_services_rounded, AppTheme.accent),
                  title: const Text('Storage Cleanup'),
                  subtitle: const Text('Scan junk, duplicates & corrupted files'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/cleanup'),
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.refresh_rounded, AppTheme.accent),
                  title: const Text('Scan Device Now'),
                  subtitle: Text(
                    scanState.isScanning
                        ? 'Scanning storage...'
                        : 'Last scan: ${scanState.lastVideosFound} videos · ${scanState.lastAudioFound} songs',
                  ),
                  trailing: scanState.isScanning
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : null,
                  onTap: scanState.isScanning
                      ? null
                      : () async {
                          final res = await ref.read(scanControllerProvider.notifier).scan(promptPermission: true);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..clearSnackBars()
                            ..showSnackBar(
                              SnackBar(
                                persist: false,
                                duration: const Duration(milliseconds: 2400),
                                content: Text('Found ${res.videosFound} videos & ${res.audioFound} songs'),
                              ),
                            );
                        },
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.create_new_folder_outlined, AppTheme.accent),
                  title: const Text('Add Custom Folder'),
                  subtitle: const Text('Index a specific folder from storage or SD card'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final count = await ref.read(mediaScannerServiceProvider).pickAndScanFolder();
                    ref.read(libraryRevisionProvider.notifier).bump();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          persist: false,
                          duration: const Duration(milliseconds: 2400),
                          content: Text('Added $count media file${count == 1 ? '' : 's'}'),
                        ),
                      );
                  },
                ),
                const Divider(height: 1, indent: 66),
                SwitchListTile(
                  secondary: _badge(Icons.sync_outlined, AppTheme.electricVioletBright),
                  title: const Text('Auto-Scan on Startup'),
                  subtitle: const Text('Refresh library automatically when app opens'),
                  value: prefs.autoScanOnLaunch,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(autoScanOnLaunch: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _sectionTitle('APPEARANCE'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Theme', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<AppThemeMode>(
                          segments: const [
                            ButtonSegment(value: AppThemeMode.amoledViolet, label: Text('AMOLED')),
                            ButtonSegment(value: AppThemeMode.darkCharcoal, label: Text('Dark')),
                            ButtonSegment(value: AppThemeMode.light, label: Text('Light')),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).setTheme(s.first),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 66),
                SwitchListTile(
                  secondary: _badge(Icons.grid_view_rounded, AppTheme.electricVioletBright),
                  title: const Text('Grid View by Default'),
                  subtitle: const Text('Use 16:9 card grid in Videos tab'),
                  value: prefs.defaultGridView,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(defaultGridView: v)),
                ),
                const Divider(height: 1, indent: 66),
                SwitchListTile(
                  secondary: _badge(Icons.hd_outlined, AppTheme.cyanAccent),
                  title: const Text('Show Quality Badges'),
                  subtitle: const Text('Display 4K / 2K / FHD tags on thumbnails'),
                  value: prefs.showQualityBadges,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(showQualityBadges: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _sectionTitle('VIDEO PLAYBACK'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('When Leaving Video (Back / Home)', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(
                        prefs.videoBackgroundMode.description,
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<VideoBackgroundMode>(
                          segments: const [
                            ButtonSegment(value: VideoBackgroundMode.pause, label: Text('Pause')),
                            ButtonSegment(value: VideoBackgroundMode.miniPlayer, label: Text('Mini')),
                            ButtonSegment(value: VideoBackgroundMode.backgroundAudio, label: Text('BG Audio')),
                          ],
                          selected: {prefs.videoBackgroundMode},
                          onSelectionChanged: (s) => ref
                              .read(appPreferencesProvider.notifier)
                              .update(prefs.copyWith(videoBackgroundMode: s.first)),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 66),
                SwitchListTile(
                  secondary: _badge(Icons.replay_rounded, AppTheme.electricVioletBright),
                  title: const Text('Auto-Resume Videos'),
                  subtitle: const Text('Continue from your last watched timestamp'),
                  value: prefs.autoResumeVideo,
                  onChanged: (v) => ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(autoResumeVideo: v)),
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.speed_rounded, const Color(0xFF60A5FA)),
                  title: const Text('Default Speed'),
                  trailing: DropdownButton<double>(
                    underline: const SizedBox.shrink(),
                    value: prefs.defaultPlaybackSpeed,
                    items: const [
                      DropdownMenuItem(value: 0.75, child: Text('0.75x')),
                      DropdownMenuItem(value: 1.0, child: Text('1.0x')),
                      DropdownMenuItem(value: 1.25, child: Text('1.25x')),
                      DropdownMenuItem(value: 1.5, child: Text('1.5x')),
                      DropdownMenuItem(value: 2.0, child: Text('2.0x')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(appPreferencesProvider.notifier).update(prefs.copyWith(defaultPlaybackSpeed: v));
                      }
                    },
                  ),
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.fast_forward_rounded, AppTheme.electricVioletBright),
                  title: const Text('Double-Tap Seek'),
                  trailing: DropdownButton<int>(
                    underline: const SizedBox.shrink(),
                    value: gestures.seekStepSeconds,
                    items: const [
                      DropdownMenuItem(value: 5, child: Text('5s')),
                      DropdownMenuItem(value: 10, child: Text('10s')),
                      DropdownMenuItem(value: 15, child: Text('15s')),
                      DropdownMenuItem(value: 30, child: Text('30s')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(gestureSettingsProvider.notifier).update(gestures.copyWith(seekStepSeconds: v));
                      }
                    },
                  ),
                ),
                const Divider(height: 1, indent: 66),
                SwitchListTile(
                  secondary: _badge(Icons.memory_rounded, AppTheme.cyanAccent),
                  title: const Text('Hardware Decoding'),
                  subtitle: const Text('GPU playback with automatic fallback'),
                  value: enh.hardwareAcceleration,
                  onChanged: (v) => ref.read(videoEnhancementProvider.notifier).update(enh.copyWith(hardwareAcceleration: v)),
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.touch_app_rounded, const Color(0xFFF472B6)),
                  title: const Text('Player Gestures'),
                  subtitle: const Text('Customize sensitivity & toggles'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings/gestures'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _sectionTitle('AUDIO & SOUND'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (Platform.isAndroid) ...[
                  ListTile(
                    leading: _badge(Icons.picture_in_picture_alt_rounded, AppTheme.accent),
                    title: const Text('Dynamic Island'),
                    subtitle: Text(
                      !_hasOverlayPermission
                          ? 'One-tap setup · Camera-aligned controls'
                          : (prefs.dynamicIslandEnabled
                              ? (prefs.dynamicIslandDockOnCamera
                                  ? 'Docks on camera when idle'
                                  : 'Stays as compact pill at top')
                              : 'Turned off'),
                    ),
                    trailing: _statusText(
                      !_hasOverlayPermission
                          ? 'Set up'
                          : (prefs.dynamicIslandEnabled
                              ? (prefs.dynamicIslandDockOnCamera ? 'Camera' : 'Pill')
                              : 'Off'),
                      active: _hasOverlayPermission && prefs.dynamicIslandEnabled,
                    ),
                    onTap: () async {
                      await DynamicIslandSheet.show(context);
                      if (mounted) _refreshOverlayPermission();
                    },
                  ),
                  const Divider(height: 1, indent: 66),
                ],
                SwitchListTile(
                  secondary: _badge(Icons.do_not_disturb_on_outlined, AppTheme.successGreen),
                  title: const Text('Bypass Audio Effects'),
                  subtitle: const Text('Play completely unprocessed audio when enabled'),
                  value: dsp.safeDirectAudio,
                  onChanged: (v) async {
                    final next = dsp.copyWith(safeDirectAudio: v, enabled: v ? dsp.enabled : true);
                    await ref.read(audioDspProvider.notifier).update(next);
                    await ref.read(audioPlaybackProvider.notifier).applyDspSettings(next);
                    await ref.read(videoPlaybackProvider.notifier).applyDspSettings(next);
                  },
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.equalizer_rounded, AppTheme.electricVioletBright),
                  title: const Text('Equalizer & Sound'),
                  subtitle: Text(
                    dsp.safeDirectAudio
                        ? 'Effects bypassed (tap to customize)'
                        : (dsp.enabled ? 'Mode: ${dsp.activePreset}' : 'Balanced · original sound'),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/equalizer'),
                ),
                const Divider(height: 1, indent: 66),
                SwitchListTile(
                  secondary: _badge(Icons.graphic_eq_rounded, AppTheme.cyanAccent),
                  title: const Text('Gapless Playback'),
                  subtitle: const Text('Seamless transitions between tracks'),
                  value: dsp.gaplessPlayback,
                  onChanged: (v) async {
                    final next = dsp.copyWith(gaplessPlayback: v);
                    await ref.read(audioDspProvider.notifier).update(next);
                    await ref.read(audioPlaybackProvider.notifier).applyDspSettings(next);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _sectionTitle('PRIVACY & DATA'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: _badge(Icons.lock_rounded, AppTheme.warningAmber),
                  title: const Text('Private Folder'),
                  subtitle: const Text('Manage PIN-locked media'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/private'),
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.restore_from_trash_rounded, AppTheme.dangerRed),
                  title: const Text('Recently Deleted'),
                  subtitle: const Text('Restore or permanently delete trashed files'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (deletedCount > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.dangerRed.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$deletedCount',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.dangerRed,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  onTap: () => context.push('/trash'),
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.cleaning_services_outlined, const Color(0xFF94A3B8)),
                  title: const Text('Clear Thumbnail Cache'),
                  subtitle: const Text('Frees temporary preview images'),
                  onTap: _clearThumbCache,
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.delete_sweep_outlined, AppTheme.dangerRed),
                  title: const Text('Clear Playback History'),
                  onTap: _confirmClearHistory,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _sectionTitle('LOCAL BACKUP'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: _badge(Icons.ios_share_rounded, const Color(0xFF60A5FA)),
                  title: const Text('Export Backup'),
                  subtitle: const Text('Save playlists, EQ & settings as JSON'),
                  onTap: () async {
                    final jsonStr = await ref.read(backupServiceProvider).exportJsonString();
                    await SharePlus.instance.share(ShareParams(text: jsonStr, subject: 'Vid4.org Backup'));
                  },
                ),
                const Divider(height: 1, indent: 66),
                ListTile(
                  leading: _badge(Icons.restore_rounded, AppTheme.electricVioletBright),
                  title: const Text('Restore Backup'),
                  onTap: _importBackupDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const MediaFlowLogo(size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Vid4.org',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'v1.0.29 · Offline video & audio player',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.9,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
}
