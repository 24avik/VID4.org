import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/cleanup/storage_cleanup_screen.dart';
import '../../features/folders/folders_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/downloader/downloader_screen.dart';
import '../../features/library/collection_screen.dart';
import '../../features/library/library_hub_screen.dart';
import '../../features/library/music_screen.dart';
import '../../features/library/videos_screen.dart';
import '../../features/player_audio/audio_player_screen.dart';
import '../../features/player_audio/equalizer_screen.dart';
import '../../features/player_video/video_player_screen.dart';
import '../../features/playlists/playlists_screen.dart';
import '../../features/private_folder/private_folder_screen.dart';
import '../../features/settings/gesture_settings_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/trash/recently_deleted_screen.dart';

CustomTransitionPage<void> _tabPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 140),
    child: child,
    transitionsBuilder: (_, animation, _, pageChild) {
      final fadeIn = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: fadeIn,
        child: pageChild,
      );
    },
  );
}

CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    child: child,
    transitionsBuilder: (_, animation, secondaryAnimation, pageChild) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final fadeIn = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
      );
      final exitShift = Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.045, 0),
      ).animate(CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic));
      return SlideTransition(
        position: exitShift,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.10, 0), end: Offset.zero).animate(enter),
          child: FadeTransition(opacity: fadeIn, child: pageChild),
        ),
      );
    },
  );
}

CustomTransitionPage<void> _modalUpPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 330),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    child: child,
    transitionsBuilder: (_, animation, secondaryAnimation, pageChild) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final fadeIn = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      );
      final scaleIn = Tween<double>(begin: 0.975, end: 1.0).animate(enter);
      final exitScale = Tween<double>(begin: 1.0, end: 0.985).animate(
        CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic),
      );
      return ScaleTransition(
        scale: exitScale,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(enter),
          child: FadeTransition(
            opacity: fadeIn,
            child: ScaleTransition(scale: scaleIn, child: pageChild),
          ),
        ),
      );
    },
  );
}

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (_, animation, _, pageChild) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic);
      return FadeTransition(opacity: curved, child: pageChild);
    },
  );
}

GoRouter buildAppRouter({String initialLocation = '/splash'}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (_, state) {
      final scheme = state.uri.scheme.toLowerCase();
      final loc = state.uri.toString().toLowerCase();
      if (scheme == 'content' ||
          scheme == 'file' ||
          loc.startsWith('/content:') ||
          loc.startsWith('/file:')) {
        return '/home';
      }
      return null;
    },
    errorBuilder: (context, _) => Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Opening Vid4.org…',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (_, state) => _fadePage(state, const SplashScreen()),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(path: '/home', pageBuilder: (_, s) => _tabPage(s, const HomeScreen())),
          GoRoute(path: '/videos', pageBuilder: (_, s) => _tabPage(s, const VideosScreen())),
          GoRoute(path: '/music', pageBuilder: (_, s) => _tabPage(s, const MusicScreen())),
          GoRoute(path: '/library', pageBuilder: (_, s) => _tabPage(s, const LibraryHubScreen())),
          GoRoute(path: '/settings', pageBuilder: (_, s) => _tabPage(s, const SettingsScreen())),
        ],
      ),
      GoRoute(path: '/downloader', pageBuilder: (_, s) => _slidePage(s, const DownloaderScreen())),
      GoRoute(path: '/folders', pageBuilder: (_, s) => _slidePage(s, const FoldersScreen())),
      GoRoute(path: '/playlists', pageBuilder: (_, s) => _slidePage(s, const PlaylistsScreen())),
      GoRoute(
        path: '/folder',
        pageBuilder: (_, state) => _slidePage(
          state,
          VideosScreen(
            folderPath: state.uri.queryParameters['path'],
            folderTitle: state.uri.queryParameters['title'] ?? 'Folder',
          ),
        ),
      ),
      GoRoute(
        path: '/history',
        pageBuilder: (_, s) => _slidePage(s, const CollectionScreen(kind: CollectionKind.history)),
      ),
      GoRoute(
        path: '/favorites',
        pageBuilder: (_, s) => _slidePage(s, const CollectionScreen(kind: CollectionKind.favorites)),
      ),
      GoRoute(
        path: '/recent',
        pageBuilder: (_, s) => _slidePage(s, const CollectionScreen(kind: CollectionKind.recentlyAdded)),
      ),
      GoRoute(
        path: '/downloads',
        pageBuilder: (_, s) => _slidePage(s, const CollectionScreen(kind: CollectionKind.downloads)),
      ),
      GoRoute(path: '/cleanup', pageBuilder: (_, s) => _slidePage(s, const StorageCleanupScreen())),
      GoRoute(
        path: '/duplicates',
        pageBuilder: (_, s) => _slidePage(s, const StorageCleanupScreen(initialTab: 1)),
      ),
      GoRoute(path: '/trash', pageBuilder: (_, s) => _slidePage(s, const RecentlyDeletedScreen())),
      GoRoute(path: '/private', pageBuilder: (_, s) => _slidePage(s, const PrivateFolderScreen())),
      GoRoute(path: '/video-player', pageBuilder: (_, s) => _modalUpPage(s, const VideoPlayerScreen())),
      GoRoute(path: '/audio-player', pageBuilder: (_, s) => _modalUpPage(s, const AudioPlayerScreen())),
      GoRoute(path: '/equalizer', pageBuilder: (_, s) => _modalUpPage(s, const EqualizerScreen())),
      GoRoute(
        path: '/settings/gestures',
        pageBuilder: (_, s) => _slidePage(s, const GestureSettingsScreen()),
      ),
    ],
  );
}
