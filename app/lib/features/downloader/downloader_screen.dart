import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum _Source { direct, youtube, instagram, facebook, tiktok, webpage }
enum _State { downloading, complete, failed }

class _Task {
  _Task(this.url, this.name);
  final String url;
  String name;
  _State state = _State.downloading;
  int received = 0;
  int? total;
  String? error;
  String? path;
}

class DownloaderScreen extends StatefulWidget {
  const DownloaderScreen({super.key});
  @override
  State<DownloaderScreen> createState() => _DownloaderScreenState();
}

class _DownloaderScreenState extends State<DownloaderScreen> {
  final _input = TextEditingController();
  final List<_Task> _tasks = [];
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  _Source _source(Uri uri) {
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
    if (host == 'youtube.com' || host.endsWith('.youtube.com') || host == 'youtu.be') return _Source.youtube;
    if (host == 'instagram.com' || host.endsWith('.instagram.com')) return _Source.instagram;
    if (host == 'facebook.com' || host.endsWith('.facebook.com') || host == 'fb.watch') return _Source.facebook;
    if (host == 'tiktok.com' || host.endsWith('.tiktok.com')) return _Source.tiktok;
    if (RegExp(r'\.(mp4|m4v|mov|mkv|webm|mp3|m4a|aac|wav|flac|ogg)$', caseSensitive: false).hasMatch(uri.path)) return _Source.direct;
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

  String _filename(Uri uri) {
    var name = uri.pathSegments.isEmpty ? '' : Uri.decodeComponent(uri.pathSegments.last);
    if (name.isEmpty || !name.contains('.')) name = 'vid4_' + DateTime.now().millisecondsSinceEpoch.toString() + '.media';
    name = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return name.length > 100 ? name.substring(name.length - 100) : name;
  }

  Future<void> _download() async {
    final uri = Uri.tryParse(_input.text.trim());
    if (uri == null || !uri.hasAuthority || (uri.scheme != 'http' && uri.scheme != 'https')) {
      setState(() => _message = 'Enter a valid HTTP or HTTPS URL.');
      return;
    }
    final source = _source(uri);
    if (source != _Source.direct) {
      setState(() => _message = source == _Source.webpage
        ? 'This is a webpage, not a direct media file. A permitted site-specific resolver is required.'
        : _sourceName(source) + ' detected. An official, permitted resolver is required; protected, private or DRM media cannot be downloaded.');
      return;
    }
    if (_busy) return;
    final task = _Task(uri.toString(), _filename(uri));
    setState(() { _busy = true; _message = 'Connecting…'; _tasks.insert(0, task); _input.clear(); });
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    File? partial;
    try {
      final request = await client.getUrl(uri);
      request.followRedirects = true;
      request.maxRedirects = 5;
      request.headers.set(HttpHeaders.userAgentHeader, 'Vid4.org media downloader');
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) throw HttpException('HTTP ' + response.statusCode.toString());
      final mime = response.headers.contentType?.mimeType.toLowerCase() ?? '';
      if (mime == 'text/html' || mime.contains('mpegurl') || mime.contains('dash+xml')) {
        throw const FormatException('The server returned a webpage or streaming manifest, not a single media file.');
      }
      if (mime.isNotEmpty && !mime.startsWith('video/') && !mime.startsWith('audio/') &&
          mime != 'application/octet-stream' && mime != 'binary/octet-stream') {
        throw FormatException('Unsupported response type: ' + mime);
      }
      final disposition = response.headers.value(HttpHeaders.contentDispositionHeader);
      final match = disposition == null ? null : RegExp(r'filename="?([^";]+)', caseSensitive: false).firstMatch(disposition);
      if (match != null) task.name = match.group(1)!.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final docs = await getApplicationDocumentsDirectory();
      final folder = Directory(p.join(docs.path, 'Vid4Downloads'));
      await folder.create(recursive: true);
      var destination = p.join(folder.path, task.name);
      if (await File(destination).exists()) {
        destination = p.join(folder.path, DateTime.now().millisecondsSinceEpoch.toString() + '_' + task.name);
      }
      partial = File(destination + '.part');
      final sink = partial.openWrite();
      task.total = response.contentLength >= 0 ? response.contentLength : null;
      if (mounted) setState(() => _message = 'Downloading to Vid4Downloads…');
      await for (final chunk in response) {
        sink.add(chunk);
        task.received += chunk.length;
        if (mounted) setState(() {});
      }
      await sink.flush();
      await sink.close();
      if (task.received == 0) throw const FormatException('The server returned an empty file.');
      await partial.rename(destination);
      task.path = destination;
      task.state = _State.complete;
      if (mounted) setState(() => _message = 'Download complete. Saved in Vid4Downloads.');
    } catch (error) {
      if (partial != null && await partial.exists()) {
        try { await partial.delete(); } catch (_) {}
      }
      task.state = _State.failed;
      task.error = error.toString();
      if (mounted) setState(() => _message = task.error);
    } finally {
      client.close(force: true);
      if (mounted) setState(() => _busy = false);
    }
  }

  String _size(int bytes) {
    if (bytes < 1024) return bytes.toString() + ' B';
    if (bytes < 1048576) return (bytes / 1024).toStringAsFixed(1) + ' KB';
    if (bytes < 1073741824) return (bytes / 1048576).toStringAsFixed(1) + ' MB';
    return (bytes / 1073741824).toStringAsFixed(2) + ' GB';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final uri = Uri.tryParse(_input.text.trim());
    final detected = uri != null && uri.hasAuthority ? _source(uri) : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Universal downloader')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.link_rounded, size: 28, color: scheme.onPrimaryContainer),
              const SizedBox(height: 12),
              Text('Paste a media URL', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer)),
              const SizedBox(height: 6),
              Text('Detect the source and download supported direct audio or video files.',
                style: TextStyle(color: scheme.onPrimaryContainer)),
              const SizedBox(height: 16),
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
                  prefixIcon: const Icon(Icons.language_rounded),
                  suffixIcon: IconButton(onPressed: () => setState(_input.clear), icon: const Icon(Icons.close)),
                  filled: true,
                  fillColor: scheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
                ),
              ),
              if (detected != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('Detected: ' + _sourceName(detected),
                  style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, height: 49,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _download,
                  icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.download_rounded),
                  label: Text(_busy ? 'Downloading…' : 'Download media'),
                )),
            ]),
          ),
          if (_message != null) ...[
            const SizedBox(height: 14),
            Container(padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12), border: Border.all(color: scheme.outlineVariant)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.info_outline, color: scheme.primary),
                const SizedBox(width: 9),
                Expanded(child: Text(_message!, style: const TextStyle(height: 1.4))),
              ])),
          ],
          const SizedBox(height: 24),
          Text('Recent downloads', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (_tasks.isEmpty)
            Container(padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(border: Border.all(color: scheme.outlineVariant), borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                Icon(Icons.download_for_offline_outlined, size: 34, color: scheme.onSurfaceVariant),
                const SizedBox(height: 8),
                const Text('Your downloads will appear here'),
              ]))
          else
            ..._tasks.map((task) => Container(
              margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(13), border: Border.all(color: scheme.outlineVariant)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(task.state == _State.complete ? Icons.check_circle : task.state == _State.failed ? Icons.error_outline : Icons.downloading,
                    color: task.state == _State.failed ? scheme.error : scheme.primary),
                  const SizedBox(width: 9),
                  Expanded(child: Text(task.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600))),
                  Text(task.state.name, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                ]),
                if (task.state == _State.downloading) ...[
                  const SizedBox(height: 9),
                  LinearProgressIndicator(value: task.total == null || task.total == 0 ? null : task.received / task.total!),
                ],
                if (task.received > 0) Padding(padding: const EdgeInsets.only(top: 6),
                  child: Text(task.total == null ? _size(task.received) :
                    _size(task.received) + ' / ' + _size(task.total!),
                    style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant))),
                if (task.error != null) Text(task.error!, style: TextStyle(color: scheme.error, fontSize: 12)),
                if (task.path != null) Text('Saved in Vid4Downloads',
                  style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11)),
              ]))),
          const SizedBox(height: 20),
          Text('Source compatibility', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Direct HTTP/HTTPS audio and video files are supported in this build. Social-platform links are detected, but need official, permitted resolver integrations. DRM, private content, sign-in restrictions and platform download restrictions are not bypassed. Downloads are stored in the app’s Vid4Downloads folder.',
            style: TextStyle(fontSize: 12, height: 1.5, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
