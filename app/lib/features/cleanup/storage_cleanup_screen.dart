import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/platform/native_media_bridge.dart';
import '../../state/app_providers.dart';
import '../widgets/ui_kit.dart';

/// Storage Cleanup screen scanning real device storage for:
/// 1) Junk files (thumbnail cache, temp/log/bak/part/crdownload, empty media & folders)
/// 2) Exact duplicate files (size + partial SHA-256 hash) with smart "Select Extras"
/// 3) Corrupted / unreadable / missing media files
class StorageCleanupScreen extends ConsumerStatefulWidget {
  const StorageCleanupScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  ConsumerState<StorageCleanupScreen> createState() => _StorageCleanupScreenState();
}

class _StorageCleanupScreenState extends ConsumerState<StorageCleanupScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.initialTab.clamp(0, 2),
  );

  bool _scanning = false;
  bool _hasScanned = false;
  int _scanPhase = 0; // 0 = cache/junk, 1 = duplicates, 2 = corrupted
  int _indexedFileCount = 0;
  Timer? _phaseTimer;
  CleanupScanReport _report = const CleanupScanReport();

  final Set<String> _selectedJunk = {};
  final Set<String> _selectedDuplicateIds = {};
  final Set<String> _selectedCorruptedIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runScan());
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _runScan() async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _scanPhase = 0;
      _selectedJunk.clear();
      _selectedDuplicateIds.clear();
      _selectedCorruptedIds.clear();
    });

    _phaseTimer?.cancel();
    _phaseTimer = Timer.periodic(const Duration(milliseconds: 550), (_) {
      if (!mounted || !_scanning) return;
      if (_scanPhase < 2) {
        setState(() => _scanPhase++);
      }
    });

    try {
      final repo = ref.read(mediaRepositoryProvider);
      final videos = await repo.getMedia(mediaType: 'video', includePrivate: false);
      final audio = await repo.getMedia(mediaType: 'audio', includePrivate: false);
      final all = [...videos, ...audio];
      if (mounted) {
        setState(() => _indexedFileCount = all.length);
      }
      final payload = all
          .map((m) => {
                'externalId': m.file.externalId,
                'uri': m.file.uri,
                'contentUri': m.file.contentUri,
                'fileName': m.file.fileName,
                'folderName': m.file.folderName,
                'mediaType': m.file.mediaType,
                'fileSize': m.file.fileSize,
                'durationMs': m.file.durationMs,
                'dateModifiedMs': m.file.dateModifiedMs,
              })
          .toList();

      final startedAt = DateTime.now();
      final result = await ref.read(nativeMediaBridgeProvider).scanCleanup(payload);
      final elapsed = DateTime.now().difference(startedAt).inMilliseconds;
      // Brief minimum pacing so the 3-step transition reads cleanly without stalling fast scans.
      if (elapsed < 450) {
        await Future<void>.delayed(Duration(milliseconds: 450 - elapsed));
      }
      if (!mounted) return;
      setState(() {
        _report = result;
        _scanPhase = 3;
        _scanning = false;
        _hasScanned = true;
        _selectedJunk.addAll(result.junkFiles.map((e) => e.id));
        for (final g in result.duplicateGroups) {
          for (var i = 1; i < g.items.length; i++) {
            _selectedDuplicateIds.add(g.items[i].externalId);
          }
        }
      });
    } finally {
      _phaseTimer?.cancel();
      if (mounted && _scanning) {
        setState(() => _scanning = false);
      }
    }
  }

  int get _selectedCount =>
      _selectedJunk.length + _selectedDuplicateIds.length + _selectedCorruptedIds.length;

  int get _selectedBytes {
    var total = 0;
    for (final j in _report.junkFiles) {
      if (_selectedJunk.contains(j.id)) total += j.fileSize;
    }
    for (final g in _report.duplicateGroups) {
      for (final item in g.items) {
        if (_selectedDuplicateIds.contains(item.externalId)) total += item.fileSize;
      }
    }
    for (final c in _report.corruptedFiles) {
      if (_selectedCorruptedIds.contains(c.id)) total += c.fileSize;
    }
    return total;
  }

  Future<void> _deleteSelected() async {
    if (_selectedCount == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clean Selected Files?'),
        content: Text(
          'Permanently delete $_selectedCount item${_selectedCount == 1 ? '' : 's'} '
          '(${Formatters.fileSize(_selectedBytes)}) from your device storage?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete Now'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final bridge = ref.read(nativeMediaBridgeProvider);
    final repo = ref.read(mediaRepositoryProvider);
    var totalFreed = 0;
    var removedItems = 0;

    final junkPaths = _report.junkFiles
        .where((j) => _selectedJunk.contains(j.id))
        .map((j) => j.uri)
        .toList();
    if (junkPaths.isNotEmpty) {
      totalFreed += await bridge.deleteJunkTargets(junkPaths);
      removedItems += junkPaths.length;
      if (junkPaths.any((p) => p.contains('vid4_thumbs'))) {
        await repo.clearAllThumbnails();
        ref.read(thumbnailServiceProvider).clearSessionCache();
        ref.read(resolvedThumbnailsProvider.notifier).clear();
        ref.read(libraryRevisionProvider.notifier).bump();
      }
    }

    final mediaTargets = <Map<String, dynamic>>[];
    for (final g in _report.duplicateGroups) {
      for (final item in g.items) {
        if (_selectedDuplicateIds.contains(item.externalId)) {
          mediaTargets.add({
            'key': item.externalId,
            'externalId': item.externalId,
            'uri': item.uri,
            'contentUri': item.contentUri,
            'fileSize': item.fileSize,
          });
        }
      }
    }
    for (final c in _report.corruptedFiles) {
      if (_selectedCorruptedIds.contains(c.id)) {
        mediaTargets.add({
          'key': c.externalId.isNotEmpty ? c.externalId : c.id,
          'externalId': c.externalId,
          'uri': c.uri,
          'contentUri': c.contentUri,
          'fileSize': c.fileSize,
        });
      }
    }

    if (mediaTargets.isNotEmpty) {
      final res = await bridge.deletePermanently(mediaTargets);
      final deletedExtIds = List<String>.from(res.deletedIds);
      totalFreed += res.bytesFreed;

      if (res.needsSystemDeleteUris.isNotEmpty) {
        final approved = await bridge.requestSystemDelete(res.needsSystemDeleteUris);
        if (approved) {
          for (final t in mediaTargets) {
            final cUri = t['contentUri'] as String?;
            final u = t['uri'] as String?;
            if (res.needsSystemDeleteUris.contains(cUri) || res.needsSystemDeleteUris.contains(u)) {
              deletedExtIds.add(t['externalId'] as String? ?? '');
            }
          }
        }
      }

      final cleanIds = deletedExtIds.where((e) => e.isNotEmpty).toList();
      await repo.deleteMediaByExternalIds(cleanIds);
      removedItems += cleanIds.length;
    }

    ref.read(libraryRevisionProvider.notifier).bump();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(milliseconds: 2800),
          content: Text(
            'Cleaned $removedItems item${removedItems == 1 ? '' : 's'}'
            '${totalFreed > 0 ? ' · Freed ${Formatters.fileSize(totalFreed)}' : ''}',
          ),
        ),
      );
    await _runScan();
  }

  void _toggleSelectTab(int tabIndex) {
    HapticFeedback.selectionClick();
    setState(() {
      if (tabIndex == 0) {
        if (_selectedJunk.length == _report.junkFiles.length) {
          _selectedJunk.clear();
        } else {
          _selectedJunk.addAll(_report.junkFiles.map((e) => e.id));
        }
      } else if (tabIndex == 1) {
        if (_selectedDuplicateIds.isNotEmpty) {
          _selectedDuplicateIds.clear();
        } else {
          for (final g in _report.duplicateGroups) {
            for (var i = 1; i < g.items.length; i++) {
              _selectedDuplicateIds.add(g.items[i].externalId);
            }
          }
        }
      } else {
        if (_selectedCorruptedIds.length == _report.corruptedFiles.length) {
          _selectedCorruptedIds.clear();
        } else {
          _selectedCorruptedIds.addAll(_report.corruptedFiles.map((e) => e.id));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final junkCount = _report.junkFiles.length;
    final dupCount = _report.duplicateGroups.fold<int>(0, (s, g) => s + (g.items.length - 1).clamp(0, 999));
    final corruptCount = _report.corruptedFiles.length;

    final junkBytes = _report.junkFiles.fold<int>(0, (s, j) => s + j.fileSize);
    final dupBytes = _report.duplicateGroups.fold<int>(
      0,
      (s, g) => s + g.items.skip(1).fold<int>(0, (ss, i) => ss + i.fileSize),
    );
    final corruptBytes = _report.corruptedFiles.fold<int>(0, (s, c) => s + c.fileSize);
    final totalReclaim = junkBytes + dupBytes + corruptBytes;
    final totalItems = junkCount + dupCount + corruptCount;

    final segments = _scanning || totalItems == 0
        ? const <double>[]
        : (totalReclaim > 0
            ? [
                junkBytes / totalReclaim,
                dupBytes / totalReclaim,
                corruptBytes / totalReclaim,
              ]
            : [
                junkCount / totalItems,
                dupCount / totalItems,
                corruptCount / totalItems,
              ]);

    final surfaceBorder = cs.outline.withValues(alpha: isDark ? 0.38 : 0.7);
    final secondaryDotColor = isDark ? const Color(0xFFD4D4D8) : const Color(0xFF52525B);
    final tertiaryDotColor = isDark ? const Color(0xFF71717A) : const Color(0xFFA1A1AA);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Storage Cleanup'),
        actions: [
          IconButton(
            tooltip: 'Rescan',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _scanning ? null : _runScan,
          ),
        ],
      ),
      body: Column(
        children: [
          // Clean tonal summary & precision scan dial (no harsh wireframe border or lonely arc)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: surfaceBorder, width: 0.7),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      RadarScanVisualizer(
                        isScanning: _scanning,
                        size: 76,
                        scanningIcon: Icons.storage_rounded,
                        completedIcon: totalItems == 0
                            ? Icons.check_rounded
                            : Icons.auto_delete_outlined,
                        accentColor: AppTheme.accent,
                        segments: segments,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _scanning
                                  ? 'Scanning Storage'
                                  : (totalReclaim > 0
                                      ? '${Formatters.fileSize(totalReclaim)} to free'
                                      : (totalItems > 0
                                          ? '$totalItems items found'
                                          : 'All clean')),
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _scanning
                                  ? (_indexedFileCount > 0
                                      ? 'Checking $_indexedFileCount media files'
                                      : 'Checking cache & media folders')
                                  : (totalItems == 0
                                      ? 'No junk, duplicates, or broken files'
                                      : 'Review items below before deleting'),
                              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                            ),
                            if (_scanning) ...[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  minHeight: 3,
                                  backgroundColor: isDark
                                      ? const Color(0xFF232329)
                                      : const Color(0xFFE4E4E7),
                                  color: AppTheme.accent,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_hasScanned && !_scanning) ...[
                    const SizedBox(height: 14),
                    Divider(height: 1, color: surfaceBorder),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryStat(
                            dotColor: AppTheme.accent,
                            label: 'Junk',
                            count: junkCount,
                            bytes: junkBytes,
                            onTap: () => _tabs.animateTo(0),
                          ),
                        ),
                        Expanded(
                          child: _SummaryStat(
                            dotColor: secondaryDotColor,
                            label: 'Dupes',
                            count: dupCount,
                            bytes: dupBytes,
                            onTap: () => _tabs.animateTo(1),
                          ),
                        ),
                        Expanded(
                          child: _SummaryStat(
                            dotColor: tertiaryDotColor,
                            label: 'Broken',
                            count: corruptCount,
                            bytes: corruptBytes,
                            onTap: () => _tabs.animateTo(2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (_scanning)
            Expanded(child: _buildScanningChecklist(cs, surfaceBorder))
          else ...[
            TabBar(
              controller: _tabs,
              tabs: [
                Tab(text: 'Junk ($junkCount)'),
                Tab(text: 'Dupes ($dupCount)'),
                Tab(text: 'Broken ($corruptCount)'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _buildJunkTab(),
                  _buildDuplicatesTab(),
                  _buildCorruptedTab(),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _selectedCount > 0 && !_scanning
          ? SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border(top: BorderSide(color: surfaceBorder)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_selectedCount selected',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          Text(
                            Formatters.fileSize(_selectedBytes),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed),
                      onPressed: _deleteSelected,
                      icon: const Icon(Icons.delete_outline_rounded, size: 19),
                      label: const Text('Clean Now'),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildScanningChecklist(ColorScheme cs, Color borderColor) {
    final steps = [
      (
        Icons.cached_rounded,
        'Cache & temp files',
        'Leftover downloads, logs & empty folders',
      ),
      (
        Icons.file_copy_outlined,
        'Duplicate copies',
        'Exact size & content fingerprint match',
      ),
      (
        Icons.broken_image_outlined,
        'Unreadable media',
        'Missing paths & corrupted video headers',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 0.7),
          ),
          child: Column(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          steps[i].$1,
                          size: 18,
                          color: _scanPhase >= i ? cs.onSurface : cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              steps[i].$2,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: _scanPhase >= i ? cs.onSurface : cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              steps[i].$3,
                              style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _ScanStepStatus(
                        isDone: _scanPhase > i,
                        isActive: _scanPhase == i,
                      ),
                    ],
                  ),
                ),
                if (i < steps.length - 1)
                  Divider(height: 1, indent: 62, endIndent: 14, color: borderColor),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Nothing is deleted automatically. You choose what to remove after the scan finishes.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant, height: 1.35),
          ),
        ),
      ],
    );
  }

  Widget _tabHeader({
    required String summary,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              summary,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            ),
            onPressed: onAction,
            child: Text(actionLabel, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildJunkTab() {
    if (_report.junkFiles.isEmpty) {
      return _cleanTabEmpty('No junk or temporary files found.');
    }
    final allSelected = _selectedJunk.length == _report.junkFiles.length;
    return Column(
      children: [
        _tabHeader(
          summary: '${_report.junkFiles.length} temporary items',
          actionLabel: allSelected ? 'Clear all' : 'Select all',
          onAction: () => _toggleSelectTab(0),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            itemCount: _report.junkFiles.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, idx) {
              final j = _report.junkFiles[idx];
              final checked = _selectedJunk.contains(j.id);
              return _CleanupItemTile(
                icon: j.category == 'cache'
                    ? Icons.cached_rounded
                    : (j.category == 'empty_folder'
                        ? Icons.folder_off_outlined
                        : Icons.description_outlined),
                title: j.name,
                subtitle: '${j.folder} · ${j.reason} · ${Formatters.fileSize(j.fileSize)}',
                checked: checked,
                onChanged: () => setState(() {
                  if (!checked) {
                    _selectedJunk.add(j.id);
                  } else {
                    _selectedJunk.remove(j.id);
                  }
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDuplicatesTab() {
    if (_report.duplicateGroups.isEmpty) {
      return _cleanTabEmpty('No duplicate media files found.');
    }
    final hasSelection = _selectedDuplicateIds.isNotEmpty;
    return Column(
      children: [
        _tabHeader(
          summary: '${_report.duplicateGroups.length} duplicate groups (first copy kept)',
          actionLabel: hasSelection ? 'Clear all' : 'Select extras',
          onAction: () => _toggleSelectTab(1),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            itemCount: _report.duplicateGroups.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, idx) {
              final g = _report.duplicateGroups[idx];
              final cs = Theme.of(context).colorScheme;
              return Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: cs.outline.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.38 : 0.7),
                    width: 0.7,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.file_copy_outlined, size: 16, color: cs.onSurface),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            g.reason,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (var i = 0; i < g.items.length; i++)
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: _selectedDuplicateIds.contains(g.items[i].externalId),
                        onChanged: (_) => setState(() {
                          final id = g.items[i].externalId;
                          if (!_selectedDuplicateIds.add(id)) _selectedDuplicateIds.remove(id);
                        }),
                        title: Text(
                          g.items[i].fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          '${g.items[i].folderName} · ${Formatters.fileSize(g.items[i].fileSize)}${i == 0 ? ' · Keep' : ' · Extra'}',
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCorruptedTab() {
    if (_report.corruptedFiles.isEmpty) {
      return _cleanTabEmpty('No corrupted or unreadable files found.');
    }
    final allSelected = _selectedCorruptedIds.length == _report.corruptedFiles.length;
    return Column(
      children: [
        _tabHeader(
          summary: '${_report.corruptedFiles.length} unreadable items',
          actionLabel: allSelected ? 'Clear all' : 'Select all',
          onAction: () => _toggleSelectTab(2),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            itemCount: _report.corruptedFiles.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, idx) {
              final c = _report.corruptedFiles[idx];
              final checked = _selectedCorruptedIds.contains(c.id);
              return _CleanupItemTile(
                icon: Icons.broken_image_outlined,
                title: c.name,
                subtitle: '${c.folder} · ${c.reason}',
                checked: checked,
                accentIcon: true,
                onChanged: () => setState(() {
                  if (!checked) {
                    _selectedCorruptedIds.add(c.id);
                  } else {
                    _selectedCorruptedIds.remove(c.id);
                  }
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cleanTabEmpty(String message) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_rounded, size: 24, color: cs.onSurface),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.dotColor,
    required this.label,
    required this.count,
    required this.bytes,
    required this.onTap,
  });

  final Color dotColor;
  final String label;
  final int count;
  final int bytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: cs.onSurface,
              ),
            ),
            Text(
              bytes > 0 ? Formatters.fileSize(bytes) : '0 B',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanStepStatus extends StatelessWidget {
  const _ScanStepStatus({required this.isDone, required this.isActive});

  final bool isDone;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (isDone) {
      return Icon(Icons.check_rounded, size: 17, color: cs.onSurface);
    }
    if (isActive) {
      return const SizedBox(
        width: 15,
        height: 15,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppTheme.accent,
        ),
      );
    }
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: cs.outline,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _CleanupItemTile extends StatelessWidget {
  const _CleanupItemTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.checked,
    required this.onChanged,
    this.accentIcon = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool checked;
  final VoidCallback onChanged;
  final bool accentIcon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cs.outline.withValues(alpha: isDark ? 0.38 : 0.7),
          width: 0.7,
        ),
      ),
      child: CheckboxListTile(
        value: checked,
        onChanged: (_) => onChanged(),
        secondary: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: accentIcon
                ? AppTheme.accent.withValues(alpha: isDark ? 0.14 : 0.08)
                : cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: accentIcon ? AppTheme.accent : cs.onSurface,
          ),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
        ),
      ),
    );
  }
}
