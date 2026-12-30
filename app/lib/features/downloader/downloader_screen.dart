import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/media_formats.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/platform/native_media_bridge.dart';
import '../../state/app_providers.dart';
import '../../state/audio_player_controller.dart';
import '../../state/video_player_controller.dart';

enum _Source { direct, youtube, instagram, facebook, tiktok, webpage }

enum _TaskState { downloading, complete, failed, canceled }

class _DownloadTask {
  _DownloadTask({required this.url, required this.name});

  final String url;
  String name;
  _TaskState state = _TaskState.downloading;
  int received = 0;
  int? total;
  String? error;
  String? path;
  int? mediaId;
  String mediaType = 'video';
}

/// Universal direct-media downloader (HTTP/HTTPS audio & video files).
///
/// Social-platform links are detected cleanly and never bypass DRM, sign-in,
/// or platform restrictions. Completed downloads are saved in `Vid4Downloads`
/// and indexed straight into the local Vid4.org library for instant playback.
class DownloaderScreen extends ConsumerStatefulWidget {
  const DownloaderScreen({super.key});

  @override
  ConsumerState<DownloaderScreen> createState() => _DownloaderScreenState();
}

class _DownloaderScreenState extends ConsumerState<DownloaderScreen> {
  static const int _maxRedirects = 5;
  static const Duration _uiThrottle = Duration(milliseconds: 150);

  final _input = TextEditingController();
  final List<_DownloadTask> _tasks = [];
  HttpClient? _activeClient;
  bool _busy = false;
  bool _cancelRequested = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _cancelRequested = true;
    _activeClient?.close(force: true);
    _activeClient = null;
    _input.dispose();
    super.dispose();
  }

  _Source _detectSource(Uri uri) {
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
    if (host == 'youtube.com' || host.endsWith('.youtube.com') || host == 'youtu.be') {
      return _Source.youtube;
    }
    if (host == 'instagram.com' || host.endsWith('.instagram.com')) {
      return _Source.instagram;
    }
    if (host == 'facebook.com' || host.endsWith('.facebook.com') || host == 'fb.watch') {
      return _Source.facebook;
    }
    if (host == 'tiktok.com' || host.endsWith('.tiktok.com')) {
      return _Source.tiktok;
    }
    final ext = _safeExtension(uri.path);
    if (ext.isNotEmpty && (MediaFormats.isVideo(ext) || MediaFormats.isAudio(ext))) {
      return _Source.direct;
    }
    return _Source.webpage;
  }

  String _sourceName(_Source source) => switch (source) {
        _Source.direct => 'Direct media file',
        _Source.youtube => 'YouTube',
        _Source.instagram => 'Instagram',
        _Source.facebook => 'Facebook',
        _Source.tiktok => 'TikTok',
        _Source.webpage => 'Website / unknown',
      };

  String _safeExtension(String rawPath) {
    final ext = p.extension(rawPath).toLowerCase().replaceFirst('.', '');
    if (ext.isEmpty) return '';
    return ext;
  }

  String? _extensionFromMime(String mime) {
    final clean = mime.toLowerCase().split(';').first.trim();
    return switch (clean) {
      'video/mp4' => 'mp4',
      'video/webm' => 'webm',
      'video/x-matroska' || 'video/mkv' => 'mkv',
      'video/quicktime' => 'mov',
      'video/x-msvideo' => 'avi',
      'video/3gpp' => '3gp',
      'video/x-flv' => 'flv',
      'video/mp2t' => 'ts',
      'audio/mpeg' || 'audio/mp3' => 'mp3',
      'audio/mp4' || 'audio/x-m4a' => 'm4a',
      'audio/aac' => 'aac',
      'audio/flac' || 'audio/x-flac' => 'flac',
      'audio/wav' || 'audio/x-wav' => 'wav',
      'audio/ogg' || 'audio/opus' => 'ogg',
      'audio/amr' => 'amr',
      _ => null,
    };
  }

  String _sanitizeFilename(String raw, {required String fallbackExt}) {
    var base = p.basename(raw.trim());
    base = base.replaceAll('..', '_').replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    while (base.startsWith('.')) {
      base = base.substring(1);
    }
    if (base.isEmpty) {
      base = 'vid4_${DateTime.now().millisecondsSinceEpoch}.$fallbackExt';
    }
    final ext = _safeExtension(base);
    if (!MediaFormats.isVideo(ext) && !MediaFormats.isAudio(ext)) {
      final stem = p.basenameWithoutExtension(base).trim();
      final safeStem = stem.isEmpty ? 'vid4_${DateTime.now().millisecondsSinceEpoch}' : stem;
      base = '$safeStem.$fallbackExt';
    }
    if (base.length > 100) {
      final keptExt = _safeExtension(base);
      final maxStem = (99 - keptExt.length).clamp(8, 90);
      final stem = p.basenameWithoutExtension(base);
      base = '${stem.substring(0, stem.length.clamp(0, maxStem))}.$keptExt';
    }
    return base;
  }

  String _filenameFromUri(Uri uri) {
    var raw = '';
    if (uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last;
      try {
        raw = Uri.decodeComponent(last);
      } catch (_) {
        raw = last;
      }
    }
    final urlExt = _safeExtension(raw);
    final fallbackExt = (MediaFormats.isVideo(urlExt) || MediaFormats.isAudio(urlExt))
        ? urlExt
        : 'mp4';
    return _sanitizeFilename(raw, fallbackExt: fallbackExt);
  }

  bool _isBlockedHost(Uri uri) {
    final host = uri.host.toLowerCase().trim();
    if (host.isEmpty) return true;
    if (host == 'localhost' || host.endsWith('.localhost')) return true;
    final ip = InternetAddress.tryParse(host.replaceAll('[', '').replaceAll(']', ''));
    if (ip == null) return false;
    if (ip.isLoopback || ip.isLinkLocal || ip.isMulticast) return true;
    if (ip.type == InternetAddressType.IPv4 && ip.address == '0.0.0.0') return true;
    return false;
  }

  Future<HttpClientResponse> _openWithSafeRedirects(HttpClient client, Uri initialUri) async {
    var current = initialUri;
    for (var hop = 0; hop <= _maxRedirects; hop++) {
      if (current.scheme != 'http' && current.scheme != 'https') {
        throw const FormatException('Only HTTP and HTTPS links are supported.');
      }
      if (!current.hasAuthority || _isBlockedHost(current)) {
        throw const FormatException('Downloads from local or invalid addresses are blocked.');
      }
      final request = await client.getUrl(current);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.userAgentHeader, 'Vid4.org/1.0.29');
      final response = await request.close();
      if (response.isRedirect) {
        final location = response.headers.value(HttpHeaders.locationHeader);
        if (location == null || location.isEmpty) {
          throw const HttpException('Redirect missing target URL.');
        }
        await response.drain<void>();
        if (hop == _maxRedirects) {
          throw const HttpException('Too many redirects.');
        }
        current = current.resolve(location);
        continue;
      }
      return response;
    }
    throw const HttpException('Too many redirects.');
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty || !mounted) return;
    setState(() {
      _input.text = text;
      _input.selection = TextSelection.collapsed(offset: text.length);
      _message = null;
      _messageIsError = false;
    });
  }

  void _cancelActiveDownload() {
    _cancelRequested = true;
    _activeClient?.close(force: true);
    _activeClient = null;
  }

  String _friendlyError(Object error) {
    final raw = error.toString();
    final lower = raw.toLowerCase();
    if (lower.contains('cleartext')) {
      return 'Android blocks unencrypted HTTP downloads. Use an HTTPS link instead.';
    }
    if (error is FormatException) return error.message;
    if (error is HttpException) return error.message;
    if (error is SocketException) {
      return 'Network error: check your internet connection and try again.';
    }
    return raw.replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '');
  }

  Future<void> _download() async {
    final rawUrl = _input.text.trim();
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || !uri.hasAuthority || (uri.scheme != 'http' && uri.scheme != 'https')) {
      setState(() {
        _message = 'Enter a valid HTTP or HTTPS media URL.';
        _messageIsError = true;
      });
      return;
    }
    if (_isBlockedHost(uri)) {
      setState(() {
        _message = 'Downloads from local loopback or invalid addresses are blocked.';
        _messageIsError = true;
      });
      return;
    }
    final source = _detectSource(uri);
    if (source != _Source.direct) {
      setState(() {
        _messageIsError = false;
        _message = source == _Source.webpage
            ? 'This looks like a webpage, not a direct audio or video file. Paste a direct .mp4, .mkv, .mp3, or similar URL.'
            : '${_sourceName(source)} links are detected, but need an official permitted integration. Private, sign-in, and DRM media cannot be downloaded.';
      });
      return;
    }
    if (_busy) return;

    final task = _DownloadTask(url: uri.toString(), name: _filenameFromUri(uri));
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    _activeClient = client;
    _cancelRequested = false;

    setState(() {
      _busy = true;
      _message = 'Connecting…';
      _messageIsError = false;
      _tasks.insert(0, task);
      _input.clear();
    });

    File? partial;
    IOSink? sink;
    try {
      final response = await _openWithSafeRedirects(client, uri);
      if (_cancelRequested) throw const _CanceledException();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.drain<void>();
        throw HttpException('Server returned HTTP ${response.statusCode}.');
      }

      final mime = response.headers.contentType?.mimeType.toLowerCase() ?? '';
      if (mime == 'text/html' || mime.contains('mpegurl') || mime.contains('dash+xml')) {
        await response.drain<void>();
        throw const FormatException(
          'The server returned a webpage or streaming manifest instead of a media file.',
        );
      }
      if (mime.isNotEmpty &&
          !mime.startsWith('video/') &&
          !mime.startsWith('audio/') &&
          mime != 'application/octet-stream' &&
          mime != 'binary/octet-stream') {
        await response.drain<void>();
        throw FormatException('Unsupported file type: $mime');
      }

      final urlExt = _safeExtension(uri.path);
      final mimeExt = _extensionFromMime(mime);
      final fallbackExt = mimeExt ??
          ((MediaFormats.isVideo(urlExt) || MediaFormats.isAudio(urlExt)) ? urlExt : 'mp4');

      final disposition = response.headers.value('content-disposition');
      if (disposition != null) {
        final utf8Match = RegExp(r"filename\*\s*=\s*UTF-8''([^;]+)", caseSensitive: false)
            .firstMatch(disposition);
        final basicMatch = RegExp(r'filename\s*=\s*"?([^";]+)"?', caseSensitive: false)
            .firstMatch(disposition);
        final rawDisp = utf8Match?.group(1) ?? basicMatch?.group(1);
        if (rawDisp != null && rawDisp.trim().isNotEmpty) {
          var decoded = rawDisp.trim();
          if (utf8Match != null) {
            try {
              decoded = Uri.decodeComponent(decoded);
            } catch (_) {}
          }
          task.name = _sanitizeFilename(decoded, fallbackExt: fallbackExt);
        }
      } else {
        task.name = _sanitizeFilename(task.name, fallbackExt: fallbackExt);
      }

      final finalExt = _safeExtension(task.name);
      task.mediaType = MediaFormats.isAudio(finalExt) || mime.startsWith('audio/')
          ? 'audio'
          : 'video';

      final docs = await getApplicationDocumentsDirectory();
      final folder = Directory(p.join(docs.path, 'Vid4Downloads'));
      await folder.create(recursive: true);
      final canonicalFolder = p.canonicalize(folder.path);

      var destination = p.join(canonicalFolder, task.name);
      if (await File(destination).exists()) {
        final stamped = '${DateTime.now().millisecondsSinceEpoch}_${task.name}';
        destination = p.join(canonicalFolder, stamped);
      }
      final canonicalDest = p.canonicalize(destination);
      if (!canonicalDest.startsWith('$canonicalFolder${p.separator}')) {
        throw const FormatException('Invalid destination filename.');
      }

      partial = File('$canonicalDest.part');
      sink = partial.openWrite();
      task.total = response.contentLength >= 0 ? response.contentLength : null;
      if (mounted) {
        setState(() {
          _message = 'Downloading to Vid4Downloads…';
          _messageIsError = false;
        });
      }

      var lastUiUpdate = DateTime.now();
      await for (final chunk in response) {
        if (_cancelRequested) throw const _CanceledException();
        sink.add(chunk);
        task.received += chunk.length;
        final now = DateTime.now();
        if (mounted && now.difference(lastUiUpdate) >= _uiThrottle) {
          lastUiUpdate = now;
          setState(() {});
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (task.received == 0) {
        throw const FormatException('The server returned an empty file.');
      }

      final savedFile = await partial.rename(canonicalDest);
      partial = null;
      task.path = savedFile.path;
      task.state = _TaskState.complete;

      final indexedId = await _indexDownloadedFile(
        path: savedFile.path,
        fileName: p.basename(savedFile.path),
        mediaType: task.mediaType,
        format: finalExt,
        mimeType: mime.isNotEmpty ? mime : '${task.mediaType}/$finalExt',
        fileSize: task.received,
      );
      task.mediaId = indexedId;

      if (mounted) {
        setState(() {
          _message = 'Download complete. Added to Downloads in your library.';
          _messageIsError = false;
        });
      }
    } on _CanceledException {
      task.state = _TaskState.canceled;
      if (mounted) {
        setState(() {
          _message = 'Download canceled.';
          _messageIsError = false;
        });
      }
    } catch (error) {
      task.state = _TaskState.failed;
      task.error = _friendlyError(error);
      if (mounted) {
        setState(() {
          _message = task.error;
          _messageIsError = true;
        });
      }
    } finally {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      if (partial != null) {
        try {
          if (await partial.exists()) await partial.delete();
        } catch (_) {}
      }
      client.close(force: true);
      if (identical(_activeClient, client)) _activeClient = null;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<int?> _indexDownloadedFile({
    required String path,
    required String fileName,
    required String mediaType,
    required String format,
    required String mimeType,
    required int fileSize,
  }) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final extId = 'dl_${path.hashCode.toUnsigned(32)}_$fileSize';
      final repo = ref.read(mediaRepositoryProvider);
      await repo.upsertScannedItems([
        NativeScanItem(
          externalId: extId,
          uri: path,
          mediaType: mediaType,
          fileName: fileName,
          title: p.basenameWithoutExtension(fileName),
          format: format,
          mimeType: mimeType,
          folderPath: p.dirname(path),
          folderName: 'Vid4Downloads',
          fileSize: fileSize,
          durationMs: 0,
          width: 0,
          height: 0,
          dateModifiedMs: now,
          dateAddedMs: now,
        ),
      ]);
      ref.read(libraryRevisionProvider.notifier).bump();
      final item = await repo.findMediaByUri(path);
      return item?.file.id;
    } catch (_) {
      return null;
    }
  }

  Future<void> _openDownloadedTask(_DownloadTask task) async {
    final path = task.path;
    if (path == null) return;
    final repo = ref.read(mediaRepositoryProvider);
    final item = (task.mediaId != null ? await repo.getMediaById(task.mediaId!) : null) ??
        await repo.findMediaByUri(path);
    if (!mounted || item == null) return;
    if (item.isVideo) {
      ref.read(videoPlaybackProvider.notifier).openMedia(item, queue: [item]);
      context.push('/video-player');
    } else {
      ref.read(audioPlaybackProvider.notifier).playTrack(item, queue: [item]);
      context.push('/audio-player');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final uri = Uri.tryParse(_input.text.trim());
    final detected = uri != null && uri.hasAuthority ? _detectSource(uri) : null;
    final bottomPad = 28 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloader'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 10, 16, bottomPad),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.link_rounded,
                          size: 20,
                          color: AppTheme.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Direct media link',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Download supported HTTP/HTTPS audio & video files',
                              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _input,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.go,
                    autocorrect: false,
                    enableSuggestions: false,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _busy ? null : _download(),
                    decoration: InputDecoration(
                      hintText: 'https://example.com/video.mp4',
                      prefixIcon: const Icon(Icons.language_rounded, size: 20),
                      suffixIcon: _input.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear',
                              onPressed: () => setState(() {
                                _input.clear();
                                _message = null;
                              }),
                              icon: const Icon(Icons.close_rounded, size: 19),
                            )
                          : IconButton(
                              tooltip: 'Paste link',
                              onPressed: _pasteFromClipboard,
                              icon: const Icon(Icons.content_paste_rounded, size: 19),
                            ),
                    ),
                  ),
                  if (detected != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: detected == _Source.direct
                            ? AppTheme.accent.withValues(alpha: 0.14)
                            : cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Detected: ${_sourceName(detected)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: detected == _Source.direct ? AppTheme.accent : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _busy ? null : _download,
                          icon: _busy
                              ? const SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download_rounded, size: 19),
                          label: Text(_busy ? 'Downloading…' : 'Download media'),
                        ),
                      ),
                      if (_busy) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _cancelActiveDownload,
                          child: const Text('Cancel'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _messageIsError
                      ? AppTheme.dangerRed.withValues(alpha: 0.55)
                      : cs.outline,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _messageIsError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
                    size: 19,
                    color: _messageIsError ? AppTheme.dangerRed : AppTheme.accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _message!,
                      style: TextStyle(fontSize: 12.5, height: 1.4, color: cs.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 10),
            child: Text(
              'Recent downloads',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
          if (_tasks.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: Column(
                  children: [
                    Icon(
                      Icons.download_for_offline_outlined,
                      size: 32,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your downloads will appear here',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final task in _tasks) _buildTaskCard(context, task),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Source compatibility',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Direct HTTP/HTTPS audio and video files are supported and indexed automatically in Downloads. Social-platform links are detected, but require official permitted integrations — DRM, private content, and sign-in restrictions are never bypassed.',
                  style: TextStyle(fontSize: 11.5, height: 1.48, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, _DownloadTask task) {
    final cs = Theme.of(context).colorScheme;
    final (icon, iconColor) = switch (task.state) {
      _TaskState.complete => (Icons.check_circle_rounded, AppTheme.accent),
      _TaskState.failed => (Icons.error_outline_rounded, AppTheme.dangerRed),
      _TaskState.canceled => (Icons.cancel_outlined, cs.onSurfaceVariant),
      _TaskState.downloading => (Icons.downloading_rounded, AppTheme.accent),
    };
    final progress = (task.total == null || task.total! <= 0)
        ? null
        : (task.received / task.total!).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 19, color: iconColor),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    task.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  task.state.name,
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ],
            ),
            if (task.state == _TaskState.downloading) ...[
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  color: AppTheme.accent,
                  minHeight: 4,
                ),
              ),
            ],
            if (task.received > 0) ...[
              const SizedBox(height: 6),
              Text(
                task.total == null
                    ? Formatters.fileSize(task.received)
                    : '${Formatters.fileSize(task.received)} / ${Formatters.fileSize(task.total!)}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
            if (task.error != null) ...[
              const SizedBox(height: 4),
              Text(
                task.error!,
                style: const TextStyle(color: AppTheme.dangerRed, fontSize: 12),
              ),
            ],
            if (task.state == _TaskState.complete && task.path != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Saved in Vid4Downloads',
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11.5),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _openDownloadedTask(task),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 17),
                    label: const Text('Play', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CanceledException implements Exception {
  const _CanceledException();
}
