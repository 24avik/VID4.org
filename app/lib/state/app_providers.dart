import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database/app_database.dart';
import '../data/platform/native_media_bridge.dart';
import '../data/repositories/media_repository.dart';
import '../data/services/backup_service.dart';
import '../data/services/media_scanner_service.dart';
import '../data/services/thumbnail_service.dart';
import '../domain/models/app_models.dart';
import '../domain/models/audio_dsp_settings.dart';
import '../domain/models/gesture_settings.dart';
import '../domain/models/video_enhancement.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final nativeMediaBridgeProvider = Provider<NativeMediaBridge>((ref) {
  return NativeMediaBridge();
});

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  return MediaRepository(ref.watch(appDatabaseProvider));
});

final mediaScannerServiceProvider = Provider<MediaScannerService>((ref) {
  return MediaScannerService(
    ref.watch(nativeMediaBridgeProvider),
    ref.watch(mediaRepositoryProvider),
  );
});

/// Live per-media resolved thumbnail paths so individual MediaThumbnail widgets
/// update the instant native extraction finishes without rebuilding entire lists.
class ResolvedThumbnailsNotifier extends Notifier<Map<int, String>> {
  @override
  Map<int, String> build() => const {};

  void setPath(int mediaId, String path) {
    if (state[mediaId] == path) return;
    state = {...state, mediaId: path};
  }

  void remove(int mediaId) {
    if (!state.containsKey(mediaId)) return;
    final next = Map<int, String>.from(state)..remove(mediaId);
    state = next;
  }

  void clear() {
    if (state.isEmpty) return;
    state = const {};
  }
}

final resolvedThumbnailsProvider =
    NotifierProvider<ResolvedThumbnailsNotifier, Map<int, String>>(
  ResolvedThumbnailsNotifier.new,
);

final thumbnailServiceProvider = Provider<ThumbnailService>((ref) {
  return ThumbnailService(
    ref.watch(nativeMediaBridgeProvider),
    ref.watch(mediaRepositoryProvider),
    onResolved: (mediaId, path) {
      if (!ref.mounted) return;
      ref.read(resolvedThumbnailsProvider.notifier).setPath(mediaId, path);
    },
  );
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(mediaRepositoryProvider));
});

/// Bump this counter whenever library rows, favorites, progress, or playlists change.
class LibraryRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final libraryRevisionProvider = NotifierProvider<LibraryRevisionNotifier, int>(
  LibraryRevisionNotifier.new,
);

/// True when the current launch opened straight into a video/audio from another app.
class ExternalLaunchNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setActive(bool value) => state = value;
}

final externalLaunchActiveProvider =
    NotifierProvider<ExternalLaunchNotifier, bool>(
  ExternalLaunchNotifier.new,
);

/// Theme mode notifier persisted in SharedPreferences.
class ThemeModeNotifier extends Notifier<AppThemeMode> {
  static const _prefKey = 'vid4_theme_mode';

  @override
  AppThemeMode build() {
    _load();
    return AppThemeMode.amoledViolet;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefKey);
      if (raw != null) {
        final match = AppThemeMode.values.where((e) => e.name == raw).firstOrNull;
        if (match != null) state = match;
      }
    } catch (_) {}
  }

  Future<void> setTheme(AppThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, mode.name);
    } catch (_) {}
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, AppThemeMode>(
  ThemeModeNotifier.new,
);

/// Video rendering & enhancement settings persisted in Drift.
class VideoEnhancementNotifier extends Notifier<VideoEnhancementSettings> {
  @override
  VideoEnhancementSettings build() {
    _load();
    return const VideoEnhancementSettings();
  }

  Future<void> _load() async {
    try {
      state = await ref.read(mediaRepositoryProvider).loadVideoSettings();
    } catch (_) {}
  }

  Future<void> update(VideoEnhancementSettings next) async {
    state = next;
    await ref.read(mediaRepositoryProvider).saveVideoSettings(next);
  }

  Future<void> applyMode(VideoEnhancementMode mode) =>
      update(VideoEnhancementSettings.preset(mode));

  Future<void> reset() => update(const VideoEnhancementSettings());
}

final videoEnhancementProvider =
    NotifierProvider<VideoEnhancementNotifier, VideoEnhancementSettings>(
  VideoEnhancementNotifier.new,
);

/// Audio DSP & Equalizer settings persisted in Drift.
class AudioDspNotifier extends Notifier<AudioDspSettings> {
  @override
  AudioDspSettings build() {
    _load();
    return const AudioDspSettings();
  }

  Future<void> _load() async {
    try {
      state = await ref.read(mediaRepositoryProvider).loadAudioSettings();
    } catch (_) {}
  }

  Future<void> update(AudioDspSettings next) async {
    state = next;
    await ref.read(mediaRepositoryProvider).saveAudioSettings(next);
  }

  /// Updates DSP state in memory immediately for smooth 60fps slider/fader drags.
  /// Call [persist] when the gesture ends to flush to SQLite.
  void updateLive(AudioDspSettings next) {
    state = next;
  }

  /// Updates a single EQ band immediately in memory and activates DSP processing.
  void setBandLive(int index, double gainDb) {
    final clamped = gainDb.clamp(-12.0, 12.0);
    if (state.use20Bands) {
      final bands = List<double>.from(state.bands20);
      if (index >= 0 && index < bands.length) bands[index] = clamped;
      state = state.copyWith(
        enabled: true,
        safeDirectAudio: false,
        bands20: bands,
        activePreset: 'Custom',
      );
    } else {
      final bands = List<double>.from(state.bands10);
      if (index >= 0 && index < bands.length) bands[index] = clamped;
      state = state.copyWith(
        enabled: true,
        safeDirectAudio: false,
        bands10: bands,
        bands20: EqPreset.interpolate10To20(bands),
        activePreset: 'Custom',
      );
    }
  }

  /// Persists the current in-memory DSP settings to Drift.
  Future<void> persist() => ref.read(mediaRepositoryProvider).saveAudioSettings(state);

  Future<void> setBand(int index, double gainDb) {
    final clamped = gainDb.clamp(-12.0, 12.0);
    if (state.use20Bands) {
      final bands = List<double>.from(state.bands20);
      if (index >= 0 && index < bands.length) bands[index] = clamped;
      return update(state.copyWith(bands20: bands, activePreset: 'Custom'));
    } else {
      final bands = List<double>.from(state.bands10);
      if (index >= 0 && index < bands.length) bands[index] = clamped;
      return update(state.copyWith(
        bands10: bands,
        bands20: EqPreset.interpolate10To20(bands),
        activePreset: 'Custom',
      ));
    }
  }

  Future<void> applyPreset(EqPreset preset) => update(state.applyPreset(preset));
}

final audioDspProvider = NotifierProvider<AudioDspNotifier, AudioDspSettings>(
  AudioDspNotifier.new,
);

/// Gesture sensitivity and per-gesture enable/disable toggles persisted in Drift.
class GestureSettingsNotifier extends Notifier<GestureSettings> {
  @override
  GestureSettings build() {
    _load();
    return const GestureSettings();
  }

  Future<void> _load() async {
    try {
      state = await ref.read(mediaRepositoryProvider).loadGestureSettings();
    } catch (_) {}
  }

  Future<void> update(GestureSettings next) async {
    state = next;
    await ref.read(mediaRepositoryProvider).saveGestureSettings(next);
  }
}

final gestureSettingsProvider =
    NotifierProvider<GestureSettingsNotifier, GestureSettings>(
  GestureSettingsNotifier.new,
);

enum PinUnlockStatus { success, wrongPin, lockedOut }

class PinUnlockResult {
  const PinUnlockResult({
    required this.status,
    this.failedAttempts = 0,
    this.attemptsUntilLockout = 5,
    this.lockoutSeconds = 0,
  });

  final PinUnlockStatus status;
  final int failedAttempts;
  final int attemptsUntilLockout;
  final int lockoutSeconds;

  bool get ok => status == PinUnlockStatus.success;
}

/// Private folder vault state (PIN hash, lockout timer, auto-lock preference).
class PrivateVaultState {
  const PrivateVaultState({
    this.hasPin = false,
    this.isUnlocked = false,
    this.storedHash,
    this.pinLength = 6,
    this.failedAttempts = 0,
    this.lockoutUntilMs = 0,
    this.autoLockOnBackground = true,
  });

  final bool hasPin;
  final bool isUnlocked;
  final String? storedHash;
  final int pinLength;
  final int failedAttempts;
  final int lockoutUntilMs;
  final bool autoLockOnBackground;

  int remainingLockoutSeconds([int? nowMs]) {
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final remMs = lockoutUntilMs - now;
    if (remMs <= 0) return 0;
    return (remMs / 1000).ceil();
  }

  bool get isLockedOut => remainingLockoutSeconds() > 0;

  PrivateVaultState copyWith({
    bool? hasPin,
    bool? isUnlocked,
    String? storedHash,
    int? pinLength,
    int? failedAttempts,
    int? lockoutUntilMs,
    bool? autoLockOnBackground,
  }) {
    return PrivateVaultState(
      hasPin: hasPin ?? this.hasPin,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      storedHash: storedHash ?? this.storedHash,
      pinLength: pinLength ?? this.pinLength,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockoutUntilMs: lockoutUntilMs ?? this.lockoutUntilMs,
      autoLockOnBackground: autoLockOnBackground ?? this.autoLockOnBackground,
    );
  }
}

class PrivateVaultNotifier extends Notifier<PrivateVaultState> {
  static const _pinKey = 'vid4_private_pin_hash';
  static const _pinLenKey = 'vid4_private_pin_len';
  static const _failedKey = 'vid4_private_failed_attempts';
  static const _lockoutKey = 'vid4_private_lockout_until';
  static const _autoLockKey = 'vid4_private_auto_lock';

  static int _lockoutThresholdFor(int attempts) {
    if (attempts >= 10) return 300; // 5 minutes
    if (attempts >= 8) return 120; // 2 minutes
    if (attempts >= 5) return 30; // 30 seconds
    return 0;
  }

  static int _nextThreshold(int attempts) {
    if (attempts < 5) return 5 - attempts;
    if (attempts < 8) return 8 - attempts;
    if (attempts < 10) return 10 - attempts;
    return 1;
  }

  @override
  PrivateVaultState build() {
    _load();
    return const PrivateVaultState();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hash = prefs.getString(_pinKey);
      final len = prefs.getInt(_pinLenKey) ?? 6;
      final failed = prefs.getInt(_failedKey) ?? 0;
      final lockout = prefs.getInt(_lockoutKey) ?? 0;
      final autoLock = prefs.getBool(_autoLockKey) ?? true;
      state = PrivateVaultState(
        hasPin: hash != null && hash.isNotEmpty,
        isUnlocked: false,
        storedHash: (hash != null && hash.isNotEmpty) ? hash : null,
        pinLength: len.clamp(4, 8),
        failedAttempts: failed,
        lockoutUntilMs: lockout,
        autoLockOnBackground: autoLock,
      );
    } catch (_) {}
  }

  Future<void> setPin(String pin) async {
    final salt = PrivatePinHelper.generateSalt();
    final hash = PrivatePinHelper.hashPin(pin, salt);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, hash);
    await prefs.setInt(_pinLenKey, pin.length.clamp(4, 8));
    await prefs.setInt(_failedKey, 0);
    await prefs.setInt(_lockoutKey, 0);
    state = state.copyWith(
      hasPin: true,
      isUnlocked: true,
      storedHash: hash,
      pinLength: pin.length.clamp(4, 8),
      failedAttempts: 0,
      lockoutUntilMs: 0,
    );
  }

  Future<PinUnlockResult> verifyAndUnlock(String pin) async {
    final rem = state.remainingLockoutSeconds();
    if (rem > 0) {
      return PinUnlockResult(
        status: PinUnlockStatus.lockedOut,
        failedAttempts: state.failedAttempts,
        attemptsUntilLockout: 0,
        lockoutSeconds: rem,
      );
    }

    final hash = state.storedHash;
    if (hash == null) {
      return const PinUnlockResult(status: PinUnlockStatus.wrongPin);
    }

    final ok = PrivatePinHelper.verifyPin(pin, hash);
    final prefs = await SharedPreferences.getInstance();
    if (ok) {
      var activeHash = hash;
      // Silently migrate legacy single-pass SHA-256 hashes to PBKDF2-HMAC-SHA256.
      if (PrivatePinHelper.needsUpgrade(hash)) {
        final newSalt = PrivatePinHelper.generateSalt();
        activeHash = PrivatePinHelper.hashPin(pin, newSalt);
        await prefs.setString(_pinKey, activeHash);
        await prefs.setInt(_pinLenKey, pin.length.clamp(4, 8));
      }
      await prefs.setInt(_failedKey, 0);
      await prefs.setInt(_lockoutKey, 0);
      state = state.copyWith(
        isUnlocked: true,
        storedHash: activeHash,
        pinLength: pin.length.clamp(4, 8),
        failedAttempts: 0,
        lockoutUntilMs: 0,
      );
      return const PinUnlockResult(status: PinUnlockStatus.success);
    }

    final nextFailed = state.failedAttempts + 1;
    final lockSecs = _lockoutThresholdFor(nextFailed);
    final untilMs = lockSecs > 0
        ? DateTime.now().millisecondsSinceEpoch + lockSecs * 1000
        : 0;
    await prefs.setInt(_failedKey, nextFailed);
    await prefs.setInt(_lockoutKey, untilMs);
    state = state.copyWith(
      failedAttempts: nextFailed,
      lockoutUntilMs: untilMs,
    );
    if (lockSecs > 0) {
      return PinUnlockResult(
        status: PinUnlockStatus.lockedOut,
        failedAttempts: nextFailed,
        attemptsUntilLockout: 0,
        lockoutSeconds: lockSecs,
      );
    }
    return PinUnlockResult(
      status: PinUnlockStatus.wrongPin,
      failedAttempts: nextFailed,
      attemptsUntilLockout: _nextThreshold(nextFailed),
    );
  }

  Future<PinUnlockResult> changePin({required String currentPin, required String newPin}) async {
    final rem = state.remainingLockoutSeconds();
    if (rem > 0) {
      return PinUnlockResult(
        status: PinUnlockStatus.lockedOut,
        failedAttempts: state.failedAttempts,
        attemptsUntilLockout: 0,
        lockoutSeconds: rem,
      );
    }

    final hash = state.storedHash;
    if (hash == null || !PrivatePinHelper.verifyPin(currentPin, hash)) {
      final prefs = await SharedPreferences.getInstance();
      final nextFailed = state.failedAttempts + 1;
      final lockSecs = _lockoutThresholdFor(nextFailed);
      final untilMs = lockSecs > 0
          ? DateTime.now().millisecondsSinceEpoch + lockSecs * 1000
          : 0;
      await prefs.setInt(_failedKey, nextFailed);
      await prefs.setInt(_lockoutKey, untilMs);
      state = state.copyWith(failedAttempts: nextFailed, lockoutUntilMs: untilMs);
      if (lockSecs > 0) {
        return PinUnlockResult(
          status: PinUnlockStatus.lockedOut,
          failedAttempts: nextFailed,
          attemptsUntilLockout: 0,
          lockoutSeconds: lockSecs,
        );
      }
      return PinUnlockResult(
        status: PinUnlockStatus.wrongPin,
        failedAttempts: nextFailed,
        attemptsUntilLockout: _nextThreshold(nextFailed),
      );
    }
    await setPin(newPin);
    return const PinUnlockResult(status: PinUnlockStatus.success);
  }

  Future<void> setAutoLockOnBackground(bool enabled) async {
    state = state.copyWith(autoLockOnBackground: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_autoLockKey, enabled);
    } catch (_) {}
  }

  bool unlock(String pin) {
    if (state.isLockedOut) return false;
    final hash = state.storedHash;
    if (hash == null) return false;
    final ok = PrivatePinHelper.verifyPin(pin, hash);
    if (ok) state = state.copyWith(isUnlocked: true, failedAttempts: 0, lockoutUntilMs: 0);
    return ok;
  }

  void lock() {
    if (!ref.mounted) return;
    if (!state.isUnlocked) return;
    state = state.copyWith(isUnlocked: false);
  }
}

final privateVaultProvider = NotifierProvider<PrivateVaultNotifier, PrivateVaultState>(
  PrivateVaultNotifier.new,
);

/// Convenient read providers reacting to libraryRevisionProvider.
final mediaStatsProvider = FutureProvider<MediaStats>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getStats();
});

final continueWatchingProvider = FutureProvider<List<MediaItemView>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getContinueWatching();
});

final recentlyAddedProvider = FutureProvider<List<MediaItemView>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getRecentlyAdded();
});

final foldersProvider = FutureProvider<List<FolderSummary>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getFolders();
});

final playlistsProvider = FutureProvider<List<PlaylistSummary>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getPlaylists();
});

final eqPresetsProvider = FutureProvider<List<EqPreset>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getEqPresets();
});

final lastScanProvider = FutureProvider<ScanHistoryData?>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getLastScan();
});

final lastInaccessibleLocationsProvider = NotifierProvider<InaccessibleLocationsNotifier, List<InaccessibleLocation>>(
  InaccessibleLocationsNotifier.new,
);

class InaccessibleLocationsNotifier extends Notifier<List<InaccessibleLocation>> {
  @override
  List<InaccessibleLocation> build() => const [];

  void setLocations(List<InaccessibleLocation> items) => state = items;
}

class ScanControllerState {
  const ScanControllerState({
    this.isScanning = false,
    this.hasCompletedInitialScan = false,
    this.permission = const MediaPermissionState(),
    this.lastVideosFound = 0,
    this.lastAudioFound = 0,
  });

  final bool isScanning;
  final bool hasCompletedInitialScan;
  final MediaPermissionState permission;
  final int lastVideosFound;
  final int lastAudioFound;

  ScanControllerState copyWith({
    bool? isScanning,
    bool? hasCompletedInitialScan,
    MediaPermissionState? permission,
    int? lastVideosFound,
    int? lastAudioFound,
  }) {
    return ScanControllerState(
      isScanning: isScanning ?? this.isScanning,
      hasCompletedInitialScan: hasCompletedInitialScan ?? this.hasCompletedInitialScan,
      permission: permission ?? this.permission,
      lastVideosFound: lastVideosFound ?? this.lastVideosFound,
      lastAudioFound: lastAudioFound ?? this.lastAudioFound,
    );
  }
}

class ScanController extends Notifier<ScanControllerState> {
  @override
  ScanControllerState build() => const ScanControllerState();

  Future<void> refreshPermission() async {
    final perm = await ref.read(mediaScannerServiceProvider).checkPermissionState();
    state = state.copyWith(permission: perm);
  }

  Future<MediaPermissionState> requestScopedPermission(String scope) async {
    final perm = await ref.read(nativeMediaBridgeProvider).requestMediaPermissions(scope: scope);
    state = state.copyWith(permission: perm);
    return perm;
  }

  Future<ScanResultSummary> scan({bool promptPermission = false}) async {
    if (state.isScanning) {
      return ScanResultSummary(
        videosFound: state.lastVideosFound,
        audioFound: state.lastAudioFound,
        isPartialAccess: state.permission.isPartialAccess,
        hasAllFilesAccess: state.permission.hasAllFilesAccess,
        inaccessibleLocations: ref.read(lastInaccessibleLocationsProvider),
        permissionDenied: state.permission.needsPermission,
      );
    }
    state = state.copyWith(isScanning: true);
    try {
      final scanner = ref.read(mediaScannerServiceProvider);
      final res = await scanner.scanAllDeviceMedia(promptPermission: promptPermission);
      final perm = await scanner.checkPermissionState();
      ref.read(lastInaccessibleLocationsProvider.notifier).setLocations(res.inaccessibleLocations);
      ref.read(thumbnailServiceProvider).resetFailures();
      ref.read(libraryRevisionProvider.notifier).bump();
      state = state.copyWith(
        isScanning: false,
        hasCompletedInitialScan: true,
        permission: perm,
        lastVideosFound: res.videosFound,
        lastAudioFound: res.audioFound,
      );
      return res;
    } catch (_) {
      state = state.copyWith(isScanning: false, hasCompletedInitialScan: true);
      return const ScanResultSummary(
        videosFound: 0,
        audioFound: 0,
        isPartialAccess: false,
        hasAllFilesAccess: false,
        inaccessibleLocations: [],
        permissionDenied: false,
      );
    }
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanControllerState>(
  ScanController.new,
);

final allVideosProvider = FutureProvider<List<MediaItemView>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getMedia(mediaType: 'video');
});

final allAudioProvider = FutureProvider<List<MediaItemView>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getMedia(mediaType: 'audio');
});

final deletedItemsProvider = FutureProvider<List<DeletedItem>>((ref) {
  ref.watch(libraryRevisionProvider);
  return ref.watch(mediaRepositoryProvider).getDeletedItems();
});

/// Real persisted user preferences powering Settings options.
class AppPreferencesState {
  const AppPreferencesState({
    this.autoScanOnLaunch = true,
    this.defaultGridView = true,
    this.showQualityBadges = true,
    this.autoResumeVideo = true,
    this.defaultPlaybackSpeed = 1.0,
    this.keepScreenOn = true,
    this.videoBackgroundMode = VideoBackgroundMode.pause,
    this.dynamicIslandEnabled = true,
    this.dynamicIslandDockOnCamera = true,
  });

  final bool autoScanOnLaunch;
  final bool defaultGridView;
  final bool showQualityBadges;
  final bool autoResumeVideo;
  final double defaultPlaybackSpeed;
  final bool keepScreenOn;
  final VideoBackgroundMode videoBackgroundMode;
  final bool dynamicIslandEnabled;
  final bool dynamicIslandDockOnCamera;

  AppPreferencesState copyWith({
    bool? autoScanOnLaunch,
    bool? defaultGridView,
    bool? showQualityBadges,
    bool? autoResumeVideo,
    double? defaultPlaybackSpeed,
    bool? keepScreenOn,
    VideoBackgroundMode? videoBackgroundMode,
    bool? dynamicIslandEnabled,
    bool? dynamicIslandDockOnCamera,
  }) {
    return AppPreferencesState(
      autoScanOnLaunch: autoScanOnLaunch ?? this.autoScanOnLaunch,
      defaultGridView: defaultGridView ?? this.defaultGridView,
      showQualityBadges: showQualityBadges ?? this.showQualityBadges,
      autoResumeVideo: autoResumeVideo ?? this.autoResumeVideo,
      defaultPlaybackSpeed: defaultPlaybackSpeed ?? this.defaultPlaybackSpeed,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      videoBackgroundMode: videoBackgroundMode ?? this.videoBackgroundMode,
      dynamicIslandEnabled: dynamicIslandEnabled ?? this.dynamicIslandEnabled,
      dynamicIslandDockOnCamera: dynamicIslandDockOnCamera ?? this.dynamicIslandDockOnCamera,
    );
  }
}

class AppPreferencesNotifier extends Notifier<AppPreferencesState> {
  static const _kAutoScan = 'pref_auto_scan';
  static const _kGrid = 'pref_default_grid';
  static const _kBadges = 'pref_quality_badges';
  static const _kResume = 'pref_auto_resume';
  static const _kSpeed = 'pref_default_speed';
  static const _kKeepOn = 'pref_keep_screen_on';
  static const _kBgMode = 'pref_video_bg_mode';
  static const _kDynamicIsland = 'pref_dynamic_island';
  static const _kIslandDock = 'pref_dynamic_island_dock';

  @override
  AppPreferencesState build() {
    _load();
    return const AppPreferencesState();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final bgName = p.getString(_kBgMode);
      final bgMode = VideoBackgroundMode.values.where((m) => m.name == bgName).firstOrNull ??
          VideoBackgroundMode.pause;
      state = AppPreferencesState(
        autoScanOnLaunch: p.getBool(_kAutoScan) ?? true,
        defaultGridView: p.getBool(_kGrid) ?? true,
        showQualityBadges: p.getBool(_kBadges) ?? true,
        autoResumeVideo: p.getBool(_kResume) ?? true,
        defaultPlaybackSpeed: p.getDouble(_kSpeed) ?? 1.0,
        keepScreenOn: p.getBool(_kKeepOn) ?? true,
        videoBackgroundMode: bgMode,
        dynamicIslandEnabled: p.getBool(_kDynamicIsland) ?? true,
        dynamicIslandDockOnCamera: p.getBool(_kIslandDock) ?? true,
      );
    } catch (_) {}
  }

  Future<void> update(AppPreferencesState next) async {
    state = next;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kAutoScan, next.autoScanOnLaunch);
      await p.setBool(_kGrid, next.defaultGridView);
      await p.setBool(_kBadges, next.showQualityBadges);
      await p.setBool(_kResume, next.autoResumeVideo);
      await p.setDouble(_kSpeed, next.defaultPlaybackSpeed);
      await p.setBool(_kKeepOn, next.keepScreenOn);
      await p.setString(_kBgMode, next.videoBackgroundMode.name);
      await p.setBool(_kDynamicIsland, next.dynamicIslandEnabled);
      await p.setBool(_kIslandDock, next.dynamicIslandDockOnCamera);
    } catch (_) {}
  }
}

final appPreferencesProvider = NotifierProvider<AppPreferencesNotifier, AppPreferencesState>(
  AppPreferencesNotifier.new,
);


