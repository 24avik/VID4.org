import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/platform/native_media_bridge.dart';
import 'data/repositories/media_repository.dart';
import 'state/app_providers.dart';
import 'state/audio_player_controller.dart';
import 'state/video_player_controller.dart';

class MediaFlowApp extends ConsumerStatefulWidget {
  const MediaFlowApp({super.key, this.initialLocation = '/splash'});

  final String initialLocation;

  @override
  ConsumerState<MediaFlowApp> createState() => _MediaFlowAppState();
}

class _MediaFlowAppState extends ConsumerState<MediaFlowApp> {
  late final _router = buildAppRouter(initialLocation: widget.initialLocation);

  @override
  void initState() {
    super.initState();
    final bridge = ref.read(nativeMediaBridgeProvider);
    bridge.setExternalMediaHandler((payload) {
      unawaited(_openExternalMedia(payload));
    });
    bridge.setOpenPlayerHandler((kind) {
      if (!mounted) return;
      final target = kind == 'video' ? '/video-player' : '/audio-player';
      final currentPath = _router.routerDelegate.currentConfiguration.uri.path;
      if (currentPath != target) {
        _router.push(target);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_checkPendingExternalMedia());
    });
  }

  Future<void> _checkPendingExternalMedia() async {
    final payload = await ref.read(nativeMediaBridgeProvider).consumePendingExternalMedia();
    if (payload != null && mounted) {
      await _openExternalMedia(payload);
    }
  }

  Future<void> _openExternalMedia(ExternalMediaPayload payload) async {
    if (!mounted) return;
    ref.read(externalLaunchActiveProvider.notifier).setActive(true);
    final repo = ref.read(mediaRepositoryProvider);
    MediaItemView item;
    try {
      item = (await repo.findMediaByUri(payload.uri)) ??
          MediaRepository.buildExternalMediaItem(payload);
    } catch (_) {
      item = MediaRepository.buildExternalMediaItem(payload);
    }
    if (!mounted) return;

    final currentPath = _router.routerDelegate.currentConfiguration.uri.path;
    final targetPath = payload.isVideo ? '/video-player' : '/audio-player';

    if (payload.isVideo) {
      await ref.read(audioPlaybackProvider.notifier).pause();
      if (!mounted) return;
      unawaited(ref.read(videoPlaybackProvider.notifier).openMedia(
            item,
            queue: [item],
            resume: item.file.id > 0,
          ));
    } else {
      await ref.read(videoPlaybackProvider.notifier).pause();
      if (!mounted) return;
      unawaited(ref.read(audioPlaybackProvider.notifier).playTrack(
            item,
            queue: [item],
          ));
    }

    if (!mounted) return;
    if (currentPath == targetPath) return;
    if (currentPath == '/splash' || currentPath == '/video-player' || currentPath == '/audio-player') {
      _router.go('/home');
      _router.push(targetPath);
    } else {
      _router.push(targetPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'Vid4.org',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(themeMode),
      themeAnimationDuration: Duration.zero,
      routerConfig: _router,
    );
  }
}
