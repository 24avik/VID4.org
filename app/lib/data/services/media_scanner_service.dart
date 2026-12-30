import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/media_formats.dart';
import '../../domain/models/app_models.dart';
import '../platform/native_media_bridge.dart';
import '../repositories/media_repository.dart';

class ScanResultSummary {
  const ScanResultSummary({
    required this.videosFound,
    required this.audioFound,
    required this.isPartialAccess,
    required this.hasAllFilesAccess,
    required this.inaccessibleLocations,
    required this.permissionDenied,
  });

  final int videosFound;
  final int audioFound;
  final bool isPartialAccess;
  final bool hasAllFilesAccess;
  final List<InaccessibleLocation> inaccessibleLocations;
  final bool permissionDenied;
}

/// Orchestrates native Android 13+/14+/legacy & iOS permissions, full MediaStore +
/// file-system scanning, and SAF tree URI folder selection into Drift SQLite.
class MediaScannerService {
  MediaScannerService(this._bridge, this._repo);

  final NativeMediaBridge _bridge;
  final MediaRepository _repo;

  Future<MediaPermissionState> checkPermissionState() async {
    if (Platform.isAndroid) {
      return _bridge.getPermissionState();
    }
    if (Platform.isIOS) {
      try {
        final photos = await Permission.photos.status;
        return MediaPermissionState(
          hasVideoAccess: photos.isGranted || photos.isLimited,
          hasFullVideoAccess: photos.isGranted,
          hasAudioAccess: true,
          isPartialAccess: photos.isLimited,
        );
      } catch (_) {
        return const MediaPermissionState();
      }
    }
    return const MediaPermissionState(
      hasVideoAccess: true,
      hasFullVideoAccess: true,
      hasAudioAccess: true,
    );
  }

  Future<MediaPermissionState> requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        return await _bridge.requestMediaPermissions();
      }
      if (Platform.isIOS) {
        final photos = await Permission.photos.request();
        return MediaPermissionState(
          hasVideoAccess: photos.isGranted || photos.isLimited,
          hasFullVideoAccess: photos.isGranted,
          hasAudioAccess: true,
          isPartialAccess: photos.isLimited,
        );
      }
      return const MediaPermissionState(
        hasVideoAccess: true,
        hasFullVideoAccess: true,
        hasAudioAccess: true,
      );
    } catch (_) {
      return const MediaPermissionState();
    }
  }

  Future<bool> openAllFilesAccessSettings() => _bridge.openAllFilesAccessSettings();
  Future<bool> openAppSettings() => _bridge.openAppSettings();

  Future<ScanResultSummary> scanAllDeviceMedia({bool promptPermission = false}) async {
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    var perm = await checkPermissionState();
    if (promptPermission && (!perm.hasFullVideoAccess || !perm.hasAudioAccess) && !perm.hasAllFilesAccess) {
      perm = await requestPermissions();
    }
    final permissionDenied = !perm.hasVideoAccess && !perm.hasAudioAccess && !perm.hasAllFilesAccess;

    final report = await _bridge.scanMedia();
    await _repo.upsertScannedItems(report.items);

    var videos = 0;
    var audio = 0;
    for (final item in report.items) {
      if (item.mediaType == 'video') {
        videos++;
      } else {
        audio++;
      }
    }

    await _repo.recordScanHistory(
      startedAtMs: startedAt,
      finishedAtMs: DateTime.now().millisecondsSinceEpoch,
      videosFound: videos,
      audioFound: audio,
      isPartialAccess: report.isPartialAccess,
      inaccessible: report.inaccessibleLocations,
    );

    return ScanResultSummary(
      videosFound: videos,
      audioFound: audio,
      isPartialAccess: report.isPartialAccess,
      hasAllFilesAccess: report.hasAllFilesAccess,
      inaccessibleLocations: report.inaccessibleLocations,
      permissionDenied: permissionDenied,
    );
  }

  /// Uses Android SAF DocumentFile tree scanner for content:// URIs, or POSIX walk otherwise.
  Future<int> pickAndScanFolder() async {
    final dirUri = await FilePicker.pickDirectory(
      dialogTitle: 'Select media folder',
    );
    if (dirUri == null) return 0;

    if (dirUri.scheme == 'content') {
      final items = await _bridge.scanSafTree(dirUri.toString());
      await _repo.upsertScannedItems(items);
      return items.length;
    }

    final dirPath = dirUri.scheme == 'file' ? dirUri.toFilePath() : dirUri.path;
    if (dirPath.isEmpty) return 0;
    return rescanFolder(dirPath);
  }

  Future<int> rescanFolder(String folderPath) async {
    if (folderPath.startsWith('content://')) {
      final items = await _bridge.scanSafTree(folderPath);
      await _repo.upsertScannedItems(items);
      return items.length;
    }

    final dir = Directory(folderPath);
    if (!await dir.exists()) return 0;

    final items = <NativeScanItem>[];
    try {
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final ext = p.extension(entity.path).toLowerCase().replaceFirst('.', '');
        final String? mediaType = MediaFormats.isVideo(ext)
            ? 'video'
            : (MediaFormats.isAudio(ext) ? 'audio' : null);
        if (mediaType == null) continue;

        final stat = await entity.stat();
        final parent = p.dirname(entity.path);
        final fileName = p.basename(entity.path);
        items.add(NativeScanItem(
          externalId: 'saf_${entity.path.hashCode.toUnsigned(32)}_${stat.size}',
          uri: entity.path,
          mediaType: mediaType,
          fileName: fileName,
          title: p.basenameWithoutExtension(entity.path),
          format: ext,
          mimeType: '$mediaType/$ext',
          folderPath: parent,
          folderName: p.basename(parent).isEmpty ? parent : p.basename(parent),
          fileSize: stat.size,
          durationMs: 0,
          width: 0,
          height: 0,
          dateModifiedMs: stat.modified.millisecondsSinceEpoch,
          dateAddedMs: stat.changed.millisecondsSinceEpoch,
        ));
      }
    } catch (_) {}

    await _repo.upsertScannedItems(items);
    return items.length;
  }

  Future<bool> triggerBackgroundWorker() => _bridge.scheduleBackgroundScan();
}
