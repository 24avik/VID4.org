import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/platform/native_media_bridge.dart';
import '../../data/repositories/media_repository.dart';
import '../../domain/models/app_models.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/ui_kit.dart';

/// Hardened PIN-protected Private Folder vault:
/// - PBKDF2-HMAC-SHA256 (20,000 rounds, CSPRNG salt, constant-time compare)
/// - Persisted brute-force escalating lockout (30s / 2m / 5m)
/// - Native Android FLAG_SECURE (blocks screenshots, recordings, & Recents previews)
/// - Automatic background lock via WidgetsBindingObserver
/// - Custom numeric keypad (prevents system keyboard caching/prediction leaks)
/// - 2-step Create -> Confirm PIN setup, Change PIN, in-vault Hide Media picker,
///   Restore, and real permanent Delete.
class PrivateFolderScreen extends ConsumerStatefulWidget {
  const PrivateFolderScreen({super.key});

  @override
  ConsumerState<PrivateFolderScreen> createState() => _PrivateFolderScreenState();
}

class _PrivateFolderScreenState extends ConsumerState<PrivateFolderScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  String _entry = '';
  String? _pendingSetupPin; // Set during Step 2 of Create PIN
  int _setupLength = 6; // Default 6-digit PIN (stronger than 4)
  String? _error;
  bool _verifying = false;
  int _lockoutSecondsLeft = 0;
  Timer? _lockoutTimer;
  NativeMediaBridge? _bridge;
  PrivateVaultNotifier? _vaultNotifier;
  VideoPlaybackNotifier? _videoNotifier;
  AudioPlaybackNotifier? _audioNotifier;
  bool _exitLocked = false;

  late final AnimationController _shakeCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bridge = ref.read(nativeMediaBridgeProvider);
    _vaultNotifier = ref.read(privateVaultProvider.notifier);
    _videoNotifier = ref.read(videoPlaybackProvider.notifier);
    _audioNotifier = ref.read(audioPlaybackProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Never allow stale unlocked state when freshly entering Private Folder.
      if (ref.read(privateVaultProvider).isUnlocked) {
        _vaultNotifier?.lock();
      }
      _bridge?.acquireSecureScreen();
      _syncLockoutTimer();
    });
  }

  void _lockOnExit() {
    if (_exitLocked) return;
    _exitLocked = true;
    try {
      _vaultNotifier?.lock();
    } catch (_) {}
    // Stop any private playback so it cannot linger or reopen from the main app.
    try {
      _videoNotifier?.stopIfPrivate();
    } catch (_) {}
    try {
      _audioNotifier?.stopIfPrivate();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      final vault = ref.read(privateVaultProvider);
      if (vault.isUnlocked && vault.autoLockOnBackground) {
        _vaultNotifier?.lock();
        if (mounted) {
          setState(() {
            _entry = '';
            _error = null;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockoutTimer?.cancel();
    _shakeCtrl.dispose();
    _bridge?.releaseSecureScreen();
    // Safety net for programmatic route replacements (context.go, swipe-away, etc.).
    Future.microtask(_lockOnExit);
    super.dispose();
  }

  void _syncLockoutTimer() {
    _lockoutTimer?.cancel();
    final rem = ref.read(privateVaultProvider).remainingLockoutSeconds();
    if (rem <= 0) {
      if (_lockoutSecondsLeft != 0 && mounted) {
        setState(() => _lockoutSecondsLeft = 0);
      }
      return;
    }
    setState(() => _lockoutSecondsLeft = rem);
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final left = ref.read(privateVaultProvider).remainingLockoutSeconds();
      if (left <= 0) {
        timer.cancel();
        setState(() {
          _lockoutSecondsLeft = 0;
          _error = null;
        });
      } else {
        setState(() => _lockoutSecondsLeft = left);
      }
    });
  }

  void _triggerError(String message, {bool clearEntry = true}) {
    HapticFeedback.heavyImpact();
    _shakeCtrl.forward(from: 0);
    setState(() {
      _error = message;
      if (clearEntry) _entry = '';
    });
  }

  int _targetLength(PrivateVaultState vault) => vault.hasPin ? vault.pinLength : _setupLength;

  Future<void> _onDigit(String digit, PrivateVaultState vault) async {
    if (_verifying || _lockoutSecondsLeft > 0) return;
    final maxLen = vault.hasPin && vault.pinLength != 4 && vault.pinLength != 6 ? 8 : _targetLength(vault);
    if (_entry.length >= maxLen) return;

    HapticFeedback.selectionClick();
    setState(() {
      _entry += digit;
      _error = null;
    });

    final expectedLen = _targetLength(vault);
    final isFixedLength = !vault.hasPin || expectedLen == 4 || expectedLen == 6;
    if (isFixedLength && _entry.length == expectedLen) {
      await Future<void>.delayed(const Duration(milliseconds: 90));
      if (!mounted) return;
      await _submitEntry(vault);
    }
  }

  void _onBackspace() {
    if (_verifying || _entry.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _entry = _entry.substring(0, _entry.length - 1);
      _error = null;
    });
  }

  void _onClear() {
    if (_verifying || _entry.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _entry = '';
      _error = null;
    });
  }

  Future<void> _submitEntry(PrivateVaultState vault) async {
    final pin = _entry;
    if (pin.length < 4) {
      _triggerError('Enter at least 4 digits', clearEntry: false);
      return;
    }

    if (!vault.hasPin) {
      // Step 1: validate strength and ask for confirmation.
      if (_pendingSetupPin == null) {
        if (PrivatePinHelper.isWeakPin(pin)) {
          _triggerError('Too easy to guess. Avoid repeated or sequential digits.');
          return;
        }
        setState(() {
          _pendingSetupPin = pin;
          _entry = '';
          _error = null;
        });
        return;
      }

      // Step 2: confirm exact match.
      if (pin != _pendingSetupPin) {
        _triggerError('PINs did not match. Try again.');
        return;
      }

      setState(() => _verifying = true);
      try {
        await ref.read(privateVaultProvider.notifier).setPin(pin);
        if (!mounted) return;
        setState(() {
          _entry = '';
          _pendingSetupPin = null;
          _error = null;
        });
      } finally {
        if (mounted) setState(() => _verifying = false);
      }
      return;
    }

    // Unlock existing vault with brute-force protection & PBKDF2 auto-upgrade.
    setState(() => _verifying = true);
    try {
      final res = await ref.read(privateVaultProvider.notifier).verifyAndUnlock(pin);
      if (!mounted) return;
      if (res.ok) {
        setState(() {
          _entry = '';
          _error = null;
          _lockoutSecondsLeft = 0;
        });
      } else if (res.status == PinUnlockStatus.lockedOut) {
        _syncLockoutTimer();
        _triggerError('Too many attempts. Locked for ${res.lockoutSeconds}s.');
      } else {
        final left = res.attemptsUntilLockout;
        final msg = left <= 3
            ? 'Incorrect PIN · $left ${left == 1 ? 'try' : 'tries'} left before lockout'
            : 'Incorrect PIN';
        _triggerError(msg);
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _openHideMediaSheet() async {
    final added = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _HideMediaPickerSheet(),
    );
    if (added != null && added > 0 && mounted) {
      ref.read(libraryRevisionProvider.notifier).bump();
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(milliseconds: 2400),
            content: Text('Moved $added item${added == 1 ? '' : 's'} to Private Folder'),
          ),
        );
    }
  }

  Future<void> _openChangePinDialog() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePinDialog(),
    );
    if (changed == true && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            persist: false,
            duration: Duration(milliseconds: 2200),
            content: Text('Private Folder PIN updated'),
          ),
        );
    }
  }

  Future<void> _deletePrivateItem(MediaItemView item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Permanently?'),
        content: Text('Remove "${item.file.title}" permanently from your device storage?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final bridge = ref.read(nativeMediaBridgeProvider);
    final res = await bridge.deletePermanently([
      {
        'key': item.file.externalId,
        'externalId': item.file.externalId,
        'uri': item.file.uri,
        'contentUri': item.file.contentUri,
        'fileSize': item.file.fileSize,
      },
    ]);
    var deleted = res.deletedIds.contains(item.file.externalId);
    if (!deleted && res.needsSystemDeleteUris.isNotEmpty) {
      deleted = await bridge.requestSystemDelete(res.needsSystemDeleteUris);
    }
    if (deleted) {
      await ref.read(mediaRepositoryProvider).deleteMediaByExternalIds([item.file.externalId]);
      ref.read(libraryRevisionProvider.notifier).bump();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vault = ref.watch(privateVaultProvider);
    ref.watch(libraryRevisionProvider);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _lockOnExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Private Folder'),
          actions: [
            if (vault.isUnlocked) ...[
              IconButton(
                tooltip: 'Hide media',
                icon: const Icon(Icons.add_rounded),
                onPressed: _openHideMediaSheet,
              ),
              PopupMenuButton<String>(
                tooltip: 'Vault security options',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) async {
                  switch (value) {
                    case 'change_pin':
                      await _openChangePinDialog();
                    case 'toggle_autolock':
                      await ref
                          .read(privateVaultProvider.notifier)
                          .setAutoLockOnBackground(!vault.autoLockOnBackground);
                    case 'lock':
                      _vaultNotifier?.lock();
                      setState(() {
                        _entry = '';
                        _error = null;
                      });
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'change_pin',
                    child: Text('Change PIN'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'toggle_autolock',
                    checked: vault.autoLockOnBackground,
                    child: const Text('Auto-lock on background'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'lock',
                    child: Text('Lock vault now'),
                  ),
                ],
              ),
            ],
          ],
        ),
        body: vault.isUnlocked ? _buildUnlockedBody(context) : _buildLockBody(context, vault),
      ),
    );
  }

  Widget _buildUnlockedBody(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = cs.outline.withValues(alpha: isDark ? 0.38 : 0.7);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 0.7),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Screen capture blocked · Hidden from library & history',
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<MediaItemView>>(
            future: ref.read(mediaRepositoryProvider).getMedia(onlyPrivate: true),
            builder: (context, snap) {
              final items = snap.data ?? const [];
              if (items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.lock_outline_rounded, size: 24, color: cs.onSurface),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Private Folder is empty',
                          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: cs.onSurface),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Move videos or audio here to hide them behind your PIN.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _openHideMediaSheet,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Hide Media'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 20 + MediaQuery.paddingOf(context).bottom),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final item = items[idx];
                  return Container(
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor, width: 0.7),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
                      leading: MediaThumbnail(item: item, width: 72, height: 48, borderRadius: 8),
                      title: Text(
                        item.file.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${item.file.format.toUpperCase()} · ${Formatters.fileSize(item.file.fileSize)}',
                        style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                      ),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Item actions',
                        icon: Icon(Icons.more_vert_rounded, size: 19, color: cs.onSurfaceVariant),
                        onSelected: (action) async {
                          if (action == 'restore') {
                            await ref.read(mediaRepositoryProvider).setMediaPrivate([item.file.id], false);
                            ref.read(libraryRevisionProvider.notifier).bump();
                          } else if (action == 'delete') {
                            await _deletePrivateItem(item);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'restore', child: Text('Restore to library')),
                          PopupMenuItem(value: 'delete', child: Text('Delete permanently')),
                        ],
                      ),
                      onTap: () {
                        if (item.isVideo) {
                          ref.read(videoPlaybackProvider.notifier).openMedia(item, queue: items);
                          context.push('/video-player');
                        } else {
                          ref.read(audioPlaybackProvider.notifier).playTrack(item, queue: items);
                          context.push('/audio-player');
                        }
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLockBody(BuildContext context, PrivateVaultState vault) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSetup = !vault.hasPin;
    final isConfirming = isSetup && _pendingSetupPin != null;
    final lockedOut = _lockoutSecondsLeft > 0;
    final targetLen = _targetLength(vault);
    final isCustomLegacyLen = vault.hasPin && vault.pinLength != 4 && vault.pinLength != 6;

    final title = lockedOut
        ? 'Vault Temporarily Locked'
        : isSetup
            ? (isConfirming ? 'Confirm Your PIN' : 'Set a Private PIN')
            : 'Enter Your PIN';

    final subtitle = lockedOut
        ? 'Try again in ${_lockoutSecondsLeft}s'
        : isSetup
            ? (isConfirming
                ? 'Re-enter your $_setupLength-digit PIN to avoid typos.'
                : 'Protects your hidden media behind a local PBKDF2 hash.')
            : 'Enter your PIN to access hidden media.';

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 28).clamp(0, double.infinity),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Calm minimal lock icon (no flashy neon glow)
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: lockedOut
                            ? AppTheme.accent.withValues(alpha: isDark ? 0.16 : 0.10)
                            : cs.surfaceContainerHigh,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: lockedOut
                              ? AppTheme.accent.withValues(alpha: 0.45)
                              : cs.outline.withValues(alpha: isDark ? 0.45 : 0.8),
                          width: 0.8,
                        ),
                      ),
                      child: Icon(
                        lockedOut
                            ? Icons.lock_clock_outlined
                            : (isSetup ? Icons.shield_outlined : Icons.lock_outline_rounded),
                        size: 24,
                        color: lockedOut ? AppTheme.accent : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: lockedOut ? AppTheme.accent : cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Masked PIN dot indicators with subtle shake animation on error
                    AnimatedBuilder(
                      animation: _shakeCtrl,
                      builder: (_, child) {
                        final offset = math.sin(_shakeCtrl.value * math.pi * 4) *
                            (1.0 - _shakeCtrl.value) *
                            9.0;
                        return Transform.translate(offset: Offset(offset, 0), child: child);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          isCustomLegacyLen ? math.max(4, _entry.length.clamp(4, 8)) : targetLen,
                          (idx) {
                            final filled = idx < _entry.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 120),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              width: filled ? 13 : 11,
                              height: filled ? 13 : 11,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: filled
                                    ? AppTheme.accent
                                    : Colors.transparent,
                                border: Border.all(
                                  color: filled
                                      ? AppTheme.accent
                                      : cs.onSurfaceVariant.withValues(alpha: 0.55),
                                  width: 1.5,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(
                      height: 30,
                      child: Center(
                        child: _error != null
                            ? Text(
                                _error!,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.accent,
                                ),
                              )
                            : (_verifying
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.accent,
                                    ),
                                  )
                                : const SizedBox.shrink()),
                      ),
                    ),

                    // Setup length switcher (6-digit recommended vs 4-digit)
                    if (isSetup && !isConfirming)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _LengthOptionChip(
                              label: '6 digits (Recommended)',
                              selected: _setupLength == 6,
                              onTap: () => setState(() {
                                _setupLength = 6;
                                _entry = '';
                                _error = null;
                              }),
                            ),
                            _LengthOptionChip(
                              label: '4 digits',
                              selected: _setupLength == 4,
                              onTap: () => setState(() {
                                _setupLength = 4;
                                _entry = '';
                                _error = null;
                              }),
                            ),
                          ],
                        ),
                      )
                    else if (isConfirming)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextButton(
                          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                          onPressed: () => setState(() {
                            _pendingSetupPin = null;
                            _entry = '';
                            _error = null;
                          }),
                          child: const Text('Start over'),
                        ),
                      ),

                    // Custom numeric keypad (avoids system keyboard caching)
                    _NumericKeypad(
                      enabled: !lockedOut && !_verifying,
                      showSubmit: isCustomLegacyLen && _entry.length >= 4,
                      onDigit: (d) => _onDigit(d, vault),
                      onBackspace: _onBackspace,
                      onClear: _onClear,
                      onSubmit: () => _submitEntry(vault),
                    ),

                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified_user_outlined, size: 13, color: cs.onSurfaceVariant),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'PBKDF2 protected · Screenshots blocked',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LengthOptionChip extends StatelessWidget {
  const _LengthOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? cs.surfaceContainerHighest : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? cs.outline : cs.outline.withValues(alpha: 0.45),
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? cs.onSurface : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _NumericKeypad extends StatelessWidget {
  const _NumericKeypad({
    required this.enabled,
    required this.showSubmit,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    required this.onSubmit,
  });

  final bool enabled;
  final bool showSubmit;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final rows = const [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < row.length; i++) ...[
                _KeyButton(
                  label: row[i],
                  enabled: enabled,
                  onTap: () => onDigit(row[i]),
                ),
                if (i < 2) const SizedBox(width: 14),
              ],
            ],
          ),
          const SizedBox(height: 10),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _IconKeyButton(
              icon: showSubmit ? Icons.check_rounded : Icons.clear_rounded,
              tooltip: showSubmit ? 'Unlock' : 'Clear',
              enabled: enabled,
              accent: showSubmit,
              onTap: showSubmit ? onSubmit : onClear,
            ),
            const SizedBox(width: 14),
            _KeyButton(
              label: '0',
              enabled: enabled,
              onTap: () => onDigit('0'),
            ),
            const SizedBox(width: 14),
            _IconKeyButton(
              icon: Icons.backspace_outlined,
              tooltip: 'Backspace',
              enabled: enabled,
              onTap: onBackspace,
            ),
          ],
        ),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: enabled ? onTap : null,
        child: Container(
          width: 62,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: cs.outline.withValues(alpha: isDark ? 0.42 : 0.75),
              width: 0.8,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: enabled ? cs.onSurface : cs.onSurfaceVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconKeyButton extends StatelessWidget {
  const _IconKeyButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: accent ? AppTheme.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 62,
            height: 54,
            child: Icon(
              icon,
              size: 21,
              color: accent
                  ? Colors.white
                  : (enabled ? cs.onSurfaceVariant : cs.onSurfaceVariant.withValues(alpha: 0.3)),
            ),
          ),
        ),
      ),
    );
  }
}

class _HideMediaPickerSheet extends ConsumerStatefulWidget {
  const _HideMediaPickerSheet();

  @override
  ConsumerState<_HideMediaPickerSheet> createState() => _HideMediaPickerSheetState();
}

class _HideMediaPickerSheetState extends ConsumerState<_HideMediaPickerSheet> {
  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Move to Private Folder',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface),
                    ),
                  ),
                  FilledButton(
                    onPressed: _selected.isEmpty
                        ? null
                        : () async {
                            await ref
                                .read(mediaRepositoryProvider)
                                .setMediaPrivate(_selected.toList(), true);
                            if (context.mounted) Navigator.pop(context, _selected.length);
                          },
                    child: Text(_selected.isEmpty ? 'Hide' : 'Hide (${_selected.length})'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<MediaItemView>>(
                future: ref.read(mediaRepositoryProvider).getMedia(includePrivate: false),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const MediaListShimmer(itemCount: 5);
                  }
                  final items = snap.data ?? const [];
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        'No public media files available to hide.',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, idx) {
                      final item = items[idx];
                      final checked = _selected.contains(item.file.id);
                      return CheckboxListTile(
                        value: checked,
                        onChanged: (_) => setState(() {
                          if (!checked) {
                            _selected.add(item.file.id);
                          } else {
                            _selected.remove(item.file.id);
                          }
                        }),
                        secondary: MediaThumbnail(item: item, width: 56, height: 38, borderRadius: 6),
                        title: Text(
                          item.file.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          '${item.file.format.toUpperCase()} · ${Formatters.fileSize(item.file.fileSize)}',
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangePinDialog extends ConsumerStatefulWidget {
  const _ChangePinDialog();

  @override
  ConsumerState<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends ConsumerState<_ChangePinDialog> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cur = _currentCtrl.text.trim();
    final next = _newCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();

    if (cur.length < 4 || next.length < 4) {
      setState(() => _error = 'PINs must be at least 4 digits.');
      return;
    }
    if (PrivatePinHelper.isWeakPin(next)) {
      setState(() => _error = 'New PIN is too easy to guess.');
      return;
    }
    if (next != confirm) {
      setState(() => _error = 'New PINs do not match.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final res = await ref
        .read(privateVaultProvider.notifier)
        .changePin(currentPin: cur, newPin: next);
    if (!mounted) return;
    if (res.ok) {
      Navigator.pop(context, true);
    } else if (res.status == PinUnlockStatus.lockedOut) {
      setState(() {
        _busy = false;
        _error = 'Too many attempts. Locked for ${res.lockoutSeconds}s.';
      });
    } else {
      final left = res.attemptsUntilLockout;
      setState(() {
        _busy = false;
        _error = left <= 3
            ? 'Current PIN is incorrect ($left ${left == 1 ? 'try' : 'tries'} left).'
            : 'Current PIN is incorrect.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: const Text('Change Vault PIN'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              maxLength: 8,
              decoration: const InputDecoration(labelText: 'Current PIN', counterText: ''),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _newCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              maxLength: 8,
              decoration: const InputDecoration(labelText: 'New PIN (4–8 digits)', counterText: ''),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _confirmCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              maxLength: 8,
              decoration: InputDecoration(
                labelText: 'Confirm new PIN',
                counterText: '',
                errorText: _error,
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: const Text('Update'),
        ),
      ],
    );
  }
}
