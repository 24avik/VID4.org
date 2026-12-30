import 'dart:convert';
import 'package:crypto/crypto.dart';

import '../../domain/models/audio_dsp_settings.dart';
import '../../domain/models/gesture_settings.dart';
import '../../domain/models/video_enhancement.dart';
import '../repositories/media_repository.dart';

/// Builds portable JSON backups of playlists, EQ presets, video/audio settings, and gesture preferences.
/// Local media files are never included in backups.
class BackupService {
  BackupService(this._repo);

  final MediaRepository _repo;

  Future<Map<String, dynamic>> exportSnapshot() async {
    final playlists = await _repo.getPlaylists();
    final eqPresets = await _repo.getEqPresets();
    final videoSettings = await _repo.loadVideoSettings();
    final audioSettings = await _repo.loadAudioSettings();
    final gestureSettings = await _repo.loadGestureSettings();

    return {
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'playlists': playlists
          .map((p) => {
                'clientPlaylistId': p.playlist.clientId,
                'name': p.playlist.name,
                'description': p.playlist.description,
                'items': p.items
                    .asMap()
                    .entries
                    .map((e) => {
                          'fileName': e.value.file.fileName,
                          'folderHint': e.value.file.folderName,
                          'durationMs': e.value.file.durationMs,
                          'fileSize': e.value.file.fileSize,
                          'mediaType': e.value.file.mediaType,
                          'orderIndex': e.key,
                        })
                    .toList(),
              })
          .toList(),
      'customEqPresets': eqPresets
          .where((p) => p.isCustom)
          .map((p) => {'name': p.name, 'bands10': p.bands10})
          .toList(),
      'videoSettings': videoSettings.toJson(),
      'audioSettings': audioSettings.toJson(),
      'gestureSettings': gestureSettings.toJson(),
    };
  }

  Future<String> exportJsonString() async {
    final snap = await exportSnapshot();
    return const JsonEncoder.withIndent('  ').convert(snap);
  }

  String checksum(String jsonPayload) =>
      sha256.convert(utf8.encode(jsonPayload)).toString();

  Future<int> importSnapshot(Map<String, dynamic> snapshot) async {
    var restored = 0;
    if (snapshot['videoSettings'] is Map<String, dynamic>) {
      await _repo.saveVideoSettings(
        VideoEnhancementSettings.fromJson(snapshot['videoSettings'] as Map<String, dynamic>),
      );
      restored++;
    }
    if (snapshot['audioSettings'] is Map<String, dynamic>) {
      await _repo.saveAudioSettings(
        AudioDspSettings.fromJson(snapshot['audioSettings'] as Map<String, dynamic>),
      );
      restored++;
    }
    if (snapshot['gestureSettings'] is Map<String, dynamic>) {
      await _repo.saveGestureSettings(
        GestureSettings.fromJson(snapshot['gestureSettings'] as Map<String, dynamic>),
      );
      restored++;
    }
    if (snapshot['customEqPresets'] is List) {
      for (final raw in snapshot['customEqPresets'] as List) {
        if (raw is Map<String, dynamic>) {
          final name = raw['name'] as String?;
          final bands = (raw['bands10'] as List?)?.map((e) => (e as num).toDouble()).toList();
          if (name != null && bands != null && bands.length == 10) {
            await _repo.saveCustomEqPreset(name, bands);
            restored++;
          }
        }
      }
    }
    if (snapshot['playlists'] is List) {
      final existing = await _repo.getPlaylists();
      final existingNames = existing.map((e) => e.playlist.name.toLowerCase()).toSet();
      final allMedia = await _repo.getMedia(includePrivate: false);
      final byFileName = {for (final m in allMedia) m.file.fileName.toLowerCase(): m.file.id};

      for (final raw in snapshot['playlists'] as List) {
        if (raw is! Map<String, dynamic>) continue;
        final name = (raw['name'] as String? ?? '').trim();
        if (name.isEmpty || existingNames.contains(name.toLowerCase())) continue;
        final created = await _repo.createPlaylist(
          name,
          description: raw['description'] as String? ?? '',
        );
        final mediaIds = <int>[];
        if (raw['items'] is List) {
          for (final item in raw['items'] as List) {
            if (item is Map<String, dynamic>) {
              final fn = (item['fileName'] as String? ?? '').toLowerCase();
              final match = byFileName[fn];
              if (match != null) mediaIds.add(match);
            }
          }
        }
        if (mediaIds.isNotEmpty) {
          await _repo.addItemsToPlaylist(created.id, mediaIds);
        }
        restored++;
      }
    }
    return restored;
  }
}
