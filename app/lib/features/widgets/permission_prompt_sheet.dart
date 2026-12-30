import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_providers.dart';

/// Clean, native-feeling permission sheet for Vid4.org:
/// left-aligned header, flat hairline-separated rows, single primary action,
/// and neutral secondary controls. Refreshes live when returning from Settings.
class PermissionPromptSheet extends ConsumerStatefulWidget {
  const PermissionPromptSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const PermissionPromptSheet(),
    );
  }

  @override
  ConsumerState<PermissionPromptSheet> createState() => _PermissionPromptSheetState();
}

class _PermissionPromptSheetState extends ConsumerState<PermissionPromptSheet>
    with WidgetsBindingObserver {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(scanControllerProvider.notifier).refreshPermission();
    });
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
    }
  }

  Future<void> _requestScope(String scope) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(scanControllerProvider.notifier).requestScopedPermission(scope);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanControllerProvider);
    final perm = scanState.permission;
    final cs = Theme.of(context).colorScheme;
    final dividerColor = cs.outline.withValues(alpha: 0.45);

    final videoGranted = perm.hasFullVideoAccess || perm.hasAllFilesAccess;
    final videoPartial = !videoGranted && perm.isPartialAccess;
    final audioGranted = perm.hasAudioAccess || perm.hasAllFilesAccess;
    final notifGranted = perm.hasNotificationAccess;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 18 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Media access',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            const SizedBox(height: 5),
            Text(
              'Allow access to find videos and music on your device. Everything stays offline.',
              style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 18),

            Divider(height: 1, color: dividerColor),
            _PermissionRow(
              icon: Icons.play_arrow_rounded,
              title: 'Videos & Movies',
              subtitle: videoPartial
                  ? 'Selected files only — open App settings for all'
                  : 'Movies, camera and downloaded clips',
              statusLabel: videoGranted ? 'Allowed' : (videoPartial ? 'Limited' : 'Allow'),
              granted: videoGranted,
              onTap: videoGranted
                  ? null
                  : (videoPartial
                      ? () => ref.read(nativeMediaBridgeProvider).openAppSettings()
                      : () => _requestScope('video')),
            ),
            Divider(height: 1, indent: 36, color: dividerColor),
            _PermissionRow(
              icon: Icons.music_note_rounded,
              title: 'Music & Audio',
              subtitle: 'Songs, recordings and podcasts',
              statusLabel: audioGranted ? 'Allowed' : 'Allow',
              granted: audioGranted,
              onTap: audioGranted ? null : () => _requestScope('audio'),
            ),
            if (perm.supportsNotificationRuntime || perm.sdkInt == 0) ...[
              Divider(height: 1, indent: 36, color: dividerColor),
              _PermissionRow(
                icon: Icons.notifications_none_rounded,
                title: 'Playback Notifications',
                subtitle: 'Status bar and lock-screen controls',
                statusLabel: notifGranted ? 'Allowed' : 'Allow',
                granted: notifGranted,
                onTap: notifGranted ? null : () => _requestScope('notifications'),
              ),
            ],
            Divider(height: 1, indent: 36, color: dividerColor),
            _PermissionRow(
              icon: Icons.folder_outlined,
              title: 'All Files Access (Optional)',
              subtitle: 'Unindexed MKV, SD card and chat folders',
              statusLabel: perm.hasAllFilesAccess ? 'On' : 'Set up',
              granted: perm.hasAllFilesAccess,
              mutedAction: true,
              onTap: () => ref.read(mediaScannerServiceProvider).openAllFilesAccessSettings(),
            ),
            Divider(height: 1, color: dividerColor),

            const SizedBox(height: 12),
            Text(
              'Android restricts private app folders (Android/data). Add hidden folders manually in Settings.',
              style: TextStyle(fontSize: 11.5, height: 1.38, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 46,
              child: FilledButton(
                onPressed: (scanState.isScanning || _busy)
                    ? null
                    : () async {
                        await ref.read(scanControllerProvider.notifier).scan(promptPermission: true);
                        if (context.mounted) Navigator.pop(context);
                      },
                child: Text(
                  scanState.isScanning
                      ? 'Scanning...'
                      : (perm.hasCoreMediaAccess ? 'Rescan Device' : 'Continue'),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: cs.onSurfaceVariant),
                    onPressed: () => ref.read(nativeMediaBridgeProvider).openAppSettings(),
                    child: const Text('App Settings'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: cs.onSurfaceVariant),
                    onPressed: () => Navigator.pop(context),
                    child: Text(perm.hasCoreMediaAccess ? 'Done' : 'Not now'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.granted,
    this.mutedAction = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String statusLabel;
  final bool granted;
  final bool mutedAction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final trailingColor = granted
        ? cs.onSurfaceVariant
        : (mutedAction ? cs.onSurfaceVariant : AppTheme.accent);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(
              granted ? Icons.check_circle_outline_rounded : icon,
              size: 20,
              color: granted ? AppTheme.accent : cs.onSurface,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              statusLabel,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: trailingColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
