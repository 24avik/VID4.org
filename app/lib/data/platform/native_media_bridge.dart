import 'package:flutter/services.dart';
import '../../domain/models/app_models.dart';

class MediaPermissionState {
  const MediaPermissionState({
    this.hasVideoAccess = false,
    this.hasFullVideoAccess = false,
    this.hasAudioAccess = false,
    this.hasAllFilesAccess = false,
    this.isPartialAccess = false,
    this.hasNotificationAccess = false,
    this.sdkInt = 0,
  });

  final bool hasVideoAccess;
  final bool hasFullVideoAccess;
  final bool hasAudioAccess;
  final bool hasAllFilesAccess;
  final bool isPartialAccess;
  final bool hasNotificationAccess;
  final int sdkInt;

  bool get needsPermission => !hasVideoAccess && !hasAudioAccess && !hasAllFilesAccess;
  bool get hasCoreMediaAccess => (hasFullVideoAccess && hasAudioAccess) || hasAllFilesAccess;
  bool get supportsNotificationRuntime => sdkInt >= 33;
  bool get supportsAllFilesAccess => sdkInt == 0 || sdkInt >= 30;

  int get coreTotalCount => supportsNotificationRuntime ? 3 : 2;
  int get coreGrantedCount {
    var count = 0;
    if (hasFullVideoAccess || hasAllFilesAccess) count++;
    if (hasAudioAccess || hasAllFilesAccess) count++;
    if (supportsNotificationRuntime && hasNotificationAccess) count++;
    return count;
  }

  String get androidVersionLabel {
    if (sdkInt >= 34) return 'Android 14+ scoped media';
    if (sdkInt == 33) return 'Android 13 scoped media';
    if (sdkInt >= 30) return 'Android 11–12 storage';
    if (sdkInt > 0) return 'Legacy storage access';
    return 'Offline device storage';
  }

  factory MediaPermissionState.fromMap(Map<Object?, Object?>? map) {
    if (map == null) return const MediaPermissionState();
    final sdk = (map['sdkInt'] as num?)?.toInt() ?? 0;
    return MediaPermissionState(
      hasVideoAccess: map['hasVideoAccess'] as bool? ?? false,
      hasFullVideoAccess: map['hasFullVideoAccess'] as bool? ?? false,
      hasAudioAccess: map['hasAudioAccess'] as bool? ?? false,
      hasAllFilesAccess: map['hasAllFilesAccess'] as bool? ?? false,
      isPartialAccess: map['isPartialAccess'] as bool? ?? false,
      hasNotificationAccess: map['hasNotificationAccess'] as bool? ?? (sdk > 0 && sdk < 33),
      sdkInt: sdk,
    );
  }
}

class NativeScanItem {
  const NativeScanItem({
    required this.externalId,
    required this.uri,
    this.contentUri,
    required this.mediaType,
    required this.fileName,
    required this.title,
    required this.format,
    required this.mimeType,
    required this.folderPath,
    required this.folderName,
    required this.fileSize,
    required this.durationMs,
    required this.width,
    required this.height,
    required this.dateModifiedMs,
    required this.dateAddedMs,
    this.artist,
    this.album,
  });

  final String externalId;
  final String uri;
  final String? contentUri;
  final String mediaType;
  final String fileName;
  final String title;
  final String format;
  final String mimeType;
  final String folderPath;
  final String folderName;
  final int fileSize;
  final int durationMs;
  final int width;
  final int height;
  final int dateModifiedMs;
  final int dateAddedMs;
  final String? artist;
  final String? album;

  factory NativeScanItem.fromMap(Map<Object?, Object?> map) {
    return NativeScanItem(
      externalId: map['externalId'] as String? ?? '',
      uri: map['uri'] as String? ?? '',
      contentUri: map['contentUri'] as String?,
      mediaType: map['mediaType'] as String? ?? 'video',
      fileName: map['fileName'] as String? ?? 'unknown',
      title: map['title'] as String? ?? 'Untitled',
      format: map['format'] as String? ?? '',
      mimeType: map['mimeType'] as String? ?? '',
      folderPath: map['folderPath'] as String? ?? '',
      folderName: map['folderName'] as String? ?? 'Folder',
      fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      width: (map['width'] as num?)?.toInt() ?? 0,
      height: (map['height'] as num?)?.toInt() ?? 0,
      dateModifiedMs: (map['dateModifiedMs'] as num?)?.toInt() ?? 0,
      dateAddedMs: (map['dateAddedMs'] as num?)?.toInt() ?? 0,
      artist: map['artist'] as String?,
      album: map['album'] as String?,
    );
  }
}

class NativeScanReport {
  const NativeScanReport({
    required this.items,
    required this.inaccessibleLocations,
    required this.isPartialAccess,
    required this.hasAllFilesAccess,
    required this.hasVideoAccess,
    required this.hasAudioAccess,
    required this.scannedAtMs,
  });

  final List<NativeScanItem> items;
  final List<InaccessibleLocation> inaccessibleLocations;
  final bool isPartialAccess;
  final bool hasAllFilesAccess;
  final bool hasVideoAccess;
  final bool hasAudioAccess;
  final int scannedAtMs;
}

/// Payload delivered when another Android app opens a video or audio file in Vid4.org.
class ExternalMediaPayload {
  const ExternalMediaPayload({
    required this.uri,
    required this.mediaType,
    required this.fileName,
    required this.title,
    required this.format,
    this.mimeType = '',
    this.fileSize = 0,
    this.durationMs = 0,
    this.width = 0,
    this.height = 0,
    this.folderName = 'External',
  });

  final String uri;
  final String mediaType; // 'video' | 'audio'
  final String fileName;
  final String title;
  final String format;
  final String mimeType;
  final int fileSize;
  final int durationMs;
  final int width;
  final int height;
  final String folderName;

  bool get isVideo => mediaType == 'video';

  static ExternalMediaPayload? fromMap(Map<Object?, Object?>? map) {
    if (map == null) return null;
    final uri = (map['uri'] as String?)?.trim() ?? '';
    if (uri.isEmpty) return null;
    final rawType = (map['mediaType'] as String?)?.toLowerCase() ?? '';
    if (rawType != 'video' && rawType != 'audio') return null;
    final fileName = (map['fileName'] as String?)?.trim().isNotEmpty == true
        ? (map['fileName'] as String).trim()
        : 'Media File';
    final title = (map['title'] as String?)?.trim().isNotEmpty == true
        ? (map['title'] as String).trim()
        : fileName;
    return ExternalMediaPayload(
      uri: uri,
      mediaType: rawType,
      fileName: fileName,
      title: title,
      format: (map['format'] as String?)?.trim().toLowerCase() ?? '',
      mimeType: (map['mimeType'] as String?)?.trim() ?? '',
      fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      width: (map['width'] as num?)?.toInt() ?? 0,
      height: (map['height'] as num?)?.toInt() ?? 0,
      folderName: (map['folderName'] as String?)?.trim().isNotEmpty == true
          ? (map['folderName'] as String).trim()
          : 'External',
    );
  }
}

/// Typed Dart wrapper over the Android Kotlin & iOS Swift `org.vid4/native_media` MethodChannel.
class NativeMediaBridge {
  static const MethodChannel _channel = MethodChannel('org.vid4/native_media');

  void Function(String action, String mediaKind, int? positionMs)? _mediaActionHandler;
  void Function(ExternalMediaPayload payload)? _externalMediaHandler;
  void Function(String mediaKind)? _openPlayerHandler;
  bool _handlerInstalled = false;

  void _ensureChannelHandler() {
    if (_handlerInstalled) return;
    _handlerInstalled = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onMediaAction') {
        final args = call.arguments as Map<Object?, Object?>?;
        final action = args?['action'] as String? ?? '';
        final mediaKind = args?['mediaKind'] as String? ?? 'audio';
        final pos = (args?['positionMs'] as num?)?.toInt();
        if (action.isNotEmpty) {
          _mediaActionHandler?.call(action, mediaKind, pos);
        }
      } else if (call.method == 'onExternalMedia') {
        final args = call.arguments as Map<Object?, Object?>?;
        final payload = ExternalMediaPayload.fromMap(args);
        if (payload != null) {
          _externalMediaHandler?.call(payload);
        }
      } else if (call.method == 'onOpenPlayer') {
        final args = call.arguments as Map<Object?, Object?>?;
        final kind = args?['kind'] as String? ?? '';
        if (kind == 'audio' || kind == 'video') {
          _openPlayerHandler?.call(kind);
        }
      }
    });
  }

  void setMediaActionHandler(
    void Function(String action, String mediaKind, int? positionMs) onAction,
  ) {
    _mediaActionHandler = onAction;
    _ensureChannelHandler();
  }

  void setExternalMediaHandler(
    void Function(ExternalMediaPayload payload) onExternalMedia,
  ) {
    _externalMediaHandler = onExternalMedia;
    _ensureChannelHandler();
  }

  void setOpenPlayerHandler(void Function(String mediaKind) onOpenPlayer) {
    _openPlayerHandler = onOpenPlayer;
    _ensureChannelHandler();
  }

  Future<bool> hasOverlayPermission() async {
    try {
      return await _channel.invokeMethod<bool>('hasOverlayPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestOverlayPermission() async {
    try {
      return await _channel.invokeMethod<bool>('requestOverlayPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setDynamicIslandEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<bool>('setDynamicIslandEnabled', {'enabled': enabled});
    } catch (_) {}
  }

  Future<void> setDynamicIslandDockEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<bool>('setDynamicIslandDockEnabled', {'enabled': enabled});
    } catch (_) {}
  }

  Future<void> previewDynamicIsland({
    String title = 'Vid4.org',
    String subtitle = 'Dynamic Island preview',
  }) async {
    try {
      await _channel.invokeMethod<bool>('previewDynamicIsland', {
        'title': title,
        'subtitle': subtitle,
      });
    } catch (_) {}
  }

  Future<bool> getDynamicIslandEnabled() async {
    try {
      return await _channel.invokeMethod<bool>('getDynamicIslandEnabled') ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<ExternalMediaPayload?> consumePendingExternalMedia() async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('consumePendingExternalMedia');
      return ExternalMediaPayload.fromMap(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> updateMediaNotification({
    required String title,
    required String subtitle,
    required bool isPlaying,
    required int durationMs,
    required int positionMs,
    required String mediaKind, // 'audio' | 'video'
    bool isPrivate = false,
  }) async {
    try {
      await _channel.invokeMethod<bool>('updateMediaNotification', {
        'title': title,
        'subtitle': subtitle,
        'isPlaying': isPlaying,
        'durationMs': durationMs,
        'positionMs': positionMs,
        'mediaKind': mediaKind,
        'isPrivate': isPrivate,
      });
    } catch (_) {}
  }

  Future<void> hideMediaNotification() async {
    try {
      await _channel.invokeMethod<bool>('hideMediaNotification');
    } catch (_) {}
  }

  Future<MediaPermissionState> getPermissionState() async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('getPermissionState');
      return MediaPermissionState.fromMap(raw);
    } catch (_) {
      return const MediaPermissionState();
    }
  }

  Future<MediaPermissionState> requestMediaPermissions({String? scope}) async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'requestMediaPermissions',
        scope == null ? null : {'scope': scope},
      );
      return MediaPermissionState.fromMap(raw);
    } catch (_) {
      return const MediaPermissionState();
    }
  }

  Future<MediaPermissionState> requestNotificationPermission() =>
      requestMediaPermissions(scope: 'notifications');

  Future<bool> openAllFilesAccessSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openAllFilesAccessSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openAppSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openAppSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<List<NativeScanItem>> scanSafTree(String treeUri) async {
    try {
      final raw = await _channel.invokeListMethod<Object?>('scanSafTree', {'treeUri': treeUri});
      if (raw == null) return const [];
      return raw
          .whereType<Map<Object?, Object?>>()
          .map(NativeScanItem.fromMap)
          .where((e) => e.externalId.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<String> resolvePlayablePath(String uri, {String? contentUri}) async {
    if (uri.startsWith('http://') || uri.startsWith('https://')) {
      return uri;
    }
    if (uri.isEmpty && (contentUri == null || contentUri.isEmpty)) {
      return '';
    }
    try {
      return await _channel.invokeMethod<String>('resolvePlayablePath', {
            'uri': uri,
            'contentUri': contentUri,
          }) ??
          (uri.isNotEmpty ? uri : (contentUri ?? ''));
    } catch (_) {
      return uri.isNotEmpty ? uri : (contentUri ?? '');
    }
  }

  Future<NativeScanReport> scanMedia() async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('scanMedia');
      if (raw == null) {
        return NativeScanReport(
          items: const [],
          inaccessibleLocations: const [],
          isPartialAccess: false,
          hasAllFilesAccess: false,
          hasVideoAccess: false,
          hasAudioAccess: false,
          scannedAtMs: DateTime.now().millisecondsSinceEpoch,
        );
      }
      final rawItems = (raw['items'] as List<Object?>?) ?? const [];
      final items = rawItems
          .whereType<Map<Object?, Object?>>()
          .map(NativeScanItem.fromMap)
          .where((e) => e.externalId.isNotEmpty)
          .toList();
      final rawInacc = (raw['inaccessibleLocations'] as List<Object?>?) ?? const [];
      final inaccessible = rawInacc.whereType<Map<Object?, Object?>>().map((e) {
        return InaccessibleLocation(
          location: e['location'] as String? ?? 'Restricted directory',
          reason: e['reason'] as String? ?? 'Platform storage restrictions apply.',
        );
      }).toList();
      return NativeScanReport(
        items: items,
        inaccessibleLocations: inaccessible,
        isPartialAccess: raw['isPartialAccess'] as bool? ?? false,
        hasAllFilesAccess: raw['hasAllFilesAccess'] as bool? ?? false,
        hasVideoAccess: raw['hasVideoAccess'] as bool? ?? false,
        hasAudioAccess: raw['hasAudioAccess'] as bool? ?? false,
        scannedAtMs: (raw['scannedAtMs'] as num?)?.toInt() ??
            DateTime.now().millisecondsSinceEpoch,
      );
    } on MissingPluginException {
      return NativeScanReport(
        items: const [],
        inaccessibleLocations: const [],
        isPartialAccess: false,
        hasAllFilesAccess: false,
        hasVideoAccess: false,
        hasAudioAccess: false,
        scannedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
    } on PlatformException catch (e) {
      return NativeScanReport(
        items: const [],
        inaccessibleLocations: [
          InaccessibleLocation(
            location: 'Device Media Scanner',
            reason: e.message ?? 'Permission or storage error.',
          ),
        ],
        isPartialAccess: false,
        hasAllFilesAccess: false,
        hasVideoAccess: false,
        hasAudioAccess: false,
        scannedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
    }
  }

  Future<bool> scheduleBackgroundScan() async {
    try {
      return await _channel.invokeMethod<bool>('scheduleBackgroundScan') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<String?> generateThumbnail(
    String uri,
    String mediaType, {
    String? fallbackPath,
    int durationMs = 0,
    bool force = false,
  }) async {
    try {
      return await _channel.invokeMethod<String>('generateThumbnail', {
        'uri': uri,
        'fallbackPath': fallbackPath,
        'mediaType': mediaType,
        'durationMs': durationMs,
        'force': force,
      });
    } catch (_) {
      return null;
    }
  }

  Future<void> setBrightness(double level) async {
    try {
      await _channel.invokeMethod<bool>('setBrightness', {'level': level.clamp(0.01, 1.0)});
    } catch (_) {}
  }

  Future<double> getBrightness() async {
    try {
      return await _channel.invokeMethod<double>('getBrightness') ?? 0.5;
    } catch (_) {
      return 0.5;
    }
  }

  Future<bool> setVolume(double level) async {
    try {
      return await _channel.invokeMethod<bool>('setVolume', {'level': level.clamp(0.0, 1.0)}) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<double> getVolume() async {
    try {
      return await _channel.invokeMethod<double>('getVolume') ?? 0.7;
    } catch (_) {
      return 0.7;
    }
  }

  Future<bool> enterPiP({int width = 16, int height = 9}) async {
    try {
      return await _channel.invokeMethod<bool>('enterPiP', {
            'width': width,
            'height': height,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> applyAudioEffects({
    required int sessionId,
    required bool enabled,
    required int bassStrength,
    required int virtualizerStrength,
  }) async {
    try {
      await _channel.invokeMethod<bool>('applyAudioEffects', {
        'sessionId': sessionId,
        'enabled': enabled,
        'bassStrength': bassStrength,
        'virtualizerStrength': virtualizerStrength,
      });
    } catch (_) {}
  }

  Future<TrashBatchResult> moveToTrash(List<Map<String, dynamic>> items) async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('moveToTrash', {'items': items});
      if (raw == null) return const TrashBatchResult();
      final trashedRaw = (raw['trashed'] as List<Object?>?) ?? const [];
      final trashed = <String, String>{};
      for (final entry in trashedRaw.whereType<Map<Object?, Object?>>()) {
        final id = entry['externalId'] as String?;
        final path = entry['trashPath'] as String?;
        if (id != null && path != null) trashed[id] = path;
      }
      final failed = ((raw['failedIds'] as List<Object?>?) ?? const []).whereType<String>().toList();
      final sysUris = ((raw['needsSystemDeleteUris'] as List<Object?>?) ?? const []).whereType<String>().toList();
      return TrashBatchResult(
        trashedPathsByExternalId: trashed,
        failedIds: failed,
        needsSystemDeleteUris: sysUris,
      );
    } catch (_) {
      return TrashBatchResult(
        failedIds: items.map((e) => e['externalId'] as String? ?? '').where((e) => e.isNotEmpty).toList(),
      );
    }
  }

  Future<String?> restoreFromTrash({required String trashPath, required String originalUri}) async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('restoreFromTrash', {
        'trashPath': trashPath,
        'originalUri': originalUri,
      });
      if (raw != null && raw['success'] == true) {
        return raw['restoredPath'] as String? ?? originalUri;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteTrashFile(String trashPath) async {
    try {
      return await _channel.invokeMethod<bool>('deleteTrashFile', {'trashPath': trashPath}) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<PermanentDeleteResult> deletePermanently(List<Map<String, dynamic>> items) async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('deletePermanently', {'items': items});
      if (raw == null) return const PermanentDeleteResult();
      return PermanentDeleteResult(
        deletedIds: ((raw['deletedIds'] as List<Object?>?) ?? const []).whereType<String>().toList(),
        failedIds: ((raw['failedIds'] as List<Object?>?) ?? const []).whereType<String>().toList(),
        needsSystemDeleteUris:
            ((raw['needsSystemDeleteUris'] as List<Object?>?) ?? const []).whereType<String>().toList(),
        bytesFreed: (raw['bytesFreed'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return const PermanentDeleteResult();
    }
  }

  Future<bool> requestSystemDelete(List<String> contentUris) async {
    try {
      return await _channel.invokeMethod<bool>('requestSystemDelete', {'contentUris': contentUris}) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<CleanupScanReport> scanCleanup(List<Map<String, dynamic>> indexedMedia) async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('scanCleanup', {
        'indexedMedia': indexedMedia,
      });
      if (raw == null) return const CleanupScanReport();

      final junkList = ((raw['junkFiles'] as List<Object?>?) ?? const [])
          .whereType<Map<Object?, Object?>>()
          .map(JunkFileItem.fromMap)
          .toList();
      final corruptedList = ((raw['corruptedFiles'] as List<Object?>?) ?? const [])
          .whereType<Map<Object?, Object?>>()
          .map(CorruptedFileItem.fromMap)
          .toList();
      final dupRaw = (raw['duplicateGroups'] as List<Object?>?) ?? const [];
      final dupGroups = dupRaw.whereType<Map<Object?, Object?>>().map((g) {
        final items = ((g['items'] as List<Object?>?) ?? const [])
            .whereType<Map<Object?, Object?>>()
            .map((m) => CleanupMediaRef.fromMap(m))
            .toList();
        return CleanupDuplicateGroup(
          groupKey: g['groupKey'] as String? ?? '',
          reason: g['reason'] as String? ?? 'Duplicate file',
          items: items,
        );
      }).toList();

      return CleanupScanReport(
        junkFiles: junkList,
        duplicateGroups: dupGroups,
        corruptedFiles: corruptedList,
        scannedAtMs: (raw['scannedAtMs'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      );
    } catch (_) {
      return const CleanupScanReport();
    }
  }

  Future<int> deleteJunkTargets(List<String> targets) async {
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>('deleteJunkTargets', {'targets': targets});
      return (raw?['bytesFreed'] as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static int _secureHoldCount = 0;

  /// Enables Android FLAG_SECURE (blocks screenshots, screen recording, and Recents previews).
  /// Ref-counted so nested Private Folder -> Player transitions never flicker unprotected.
  Future<void> acquireSecureScreen() async {
    _secureHoldCount++;
    if (_secureHoldCount == 1) {
      try {
        await _channel.invokeMethod<bool>('setSecureScreen', {'enabled': true});
      } catch (_) {}
    }
  }

  /// Releases one FLAG_SECURE hold; disables FLAG_SECURE when count reaches zero.
  Future<void> releaseSecureScreen() async {
    if (_secureHoldCount > 0) _secureHoldCount--;
    if (_secureHoldCount == 0) {
      try {
        await _channel.invokeMethod<bool>('setSecureScreen', {'enabled': false});
      } catch (_) {}
    }
  }
}

class TrashBatchResult {
  const TrashBatchResult({
    this.trashedPathsByExternalId = const {},
    this.failedIds = const [],
    this.needsSystemDeleteUris = const [],
  });

  final Map<String, String> trashedPathsByExternalId;
  final List<String> failedIds;
  final List<String> needsSystemDeleteUris;
}

class PermanentDeleteResult {
  const PermanentDeleteResult({
    this.deletedIds = const [],
    this.failedIds = const [],
    this.needsSystemDeleteUris = const [],
    this.bytesFreed = 0,
  });

  final List<String> deletedIds;
  final List<String> failedIds;
  final List<String> needsSystemDeleteUris;
  final int bytesFreed;
}

class JunkFileItem {
  const JunkFileItem({
    required this.id,
    required this.uri,
    required this.name,
    required this.folder,
    required this.category,
    required this.fileSize,
    required this.reason,
  });

  final String id;
  final String uri;
  final String name;
  final String folder;
  final String category;
  final int fileSize;
  final String reason;

  factory JunkFileItem.fromMap(Map<Object?, Object?> map) => JunkFileItem(
        id: map['id'] as String? ?? '',
        uri: map['uri'] as String? ?? '',
        name: map['name'] as String? ?? 'Junk',
        folder: map['folder'] as String? ?? 'Storage',
        category: map['category'] as String? ?? 'temp',
        fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
        reason: map['reason'] as String? ?? 'Temporary file',
      );
}

class CorruptedFileItem {
  const CorruptedFileItem({
    required this.id,
    required this.externalId,
    required this.uri,
    this.contentUri,
    required this.name,
    required this.folder,
    required this.mediaType,
    required this.fileSize,
    required this.reason,
  });

  final String id;
  final String externalId;
  final String uri;
  final String? contentUri;
  final String name;
  final String folder;
  final String mediaType;
  final int fileSize;
  final String reason;

  factory CorruptedFileItem.fromMap(Map<Object?, Object?> map) => CorruptedFileItem(
        id: map['id'] as String? ?? '',
        externalId: map['externalId'] as String? ?? '',
        uri: map['uri'] as String? ?? '',
        contentUri: map['contentUri'] as String?,
        name: map['name'] as String? ?? 'File',
        folder: map['folder'] as String? ?? 'Storage',
        mediaType: map['mediaType'] as String? ?? 'video',
        fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
        reason: map['reason'] as String? ?? 'Unreadable file',
      );
}

class CleanupMediaRef {
  const CleanupMediaRef({
    required this.externalId,
    required this.uri,
    this.contentUri,
    required this.fileName,
    required this.folderName,
    required this.mediaType,
    required this.fileSize,
    required this.dateModifiedMs,
  });

  final String externalId;
  final String uri;
  final String? contentUri;
  final String fileName;
  final String folderName;
  final String mediaType;
  final int fileSize;
  final int dateModifiedMs;

  factory CleanupMediaRef.fromMap(Map<Object?, Object?> map) => CleanupMediaRef(
        externalId: map['externalId'] as String? ?? '',
        uri: map['uri'] as String? ?? '',
        contentUri: map['contentUri'] as String?,
        fileName: map['fileName'] as String? ?? 'file',
        folderName: map['folderName'] as String? ?? 'Storage',
        mediaType: map['mediaType'] as String? ?? 'video',
        fileSize: (map['fileSize'] as num?)?.toInt() ?? 0,
        dateModifiedMs: (map['dateModifiedMs'] as num?)?.toInt() ?? 0,
      );
}

class CleanupDuplicateGroup {
  const CleanupDuplicateGroup({
    required this.groupKey,
    required this.reason,
    required this.items,
  });

  final String groupKey;
  final String reason;
  final List<CleanupMediaRef> items;
}

class CleanupScanReport {
  const CleanupScanReport({
    this.junkFiles = const [],
    this.duplicateGroups = const [],
    this.corruptedFiles = const [],
    this.scannedAtMs = 0,
  });

  final List<JunkFileItem> junkFiles;
  final List<CleanupDuplicateGroup> duplicateGroups;
  final List<CorruptedFileItem> corruptedFiles;
  final int scannedAtMs;
}
