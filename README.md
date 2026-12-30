<div align="center">
  <img src="app/assets/images/vid4_logo.png" alt="Vid4.org logo" width="112" height="112" />

  <h1>Vid4.org</h1>

  <p><strong>Open-source, offline-first video &amp; audio player for Android &amp; iOS.</strong><br/>
  Built with Flutter, <code>media_kit</code> (libmpv), Drift (SQLite), and native Kotlin/Swift bridges.</p>

  <p>
    <a href="https://github.com/24avik/VID4.org/raw/main/releases/Vid4.org-release.apk">
      <img src="https://img.shields.io/badge/Download_APK-v1.0.28_(35.9_MB)-E11D48?style=for-the-badge&logo=android&logoColor=white" alt="Download Vid4.org v1.0.28 APK" />
    </a>
    <a href="https://github.com/24avik/VID4.org/releases/tag/v1.0.28">
      <img src="https://img.shields.io/badge/Release-v1.0.28-18181B?style=for-the-badge&logo=github&logoColor=white" alt="GitHub Release v1.0.28" />
    </a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.50" />
    <img src="https://img.shields.io/badge/Android-7.0+_(API_24--36)-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Android API 24-36" />
    <img src="https://img.shields.io/badge/Offline_First-No_Tracking-0A0A0D?style=flat-square" alt="Offline First" />
    <img src="https://img.shields.io/badge/Open_Source-Community-E11D48?style=flat-square" alt="Open Source" />
  </p>

  <p>
    <a href="#download-android-apk">Download</a> ·
    <a href="#features">Features</a> ·
    <a href="#architecture">Architecture</a> ·
    <a href="#build-from-source">Build</a> ·
    <a href="#contributing">Contributing</a>
  </p>
</div>

---

## Why Vid4.org?

Vid4.org is a clean, ad-free, open-source media player designed around an AMOLED dark interface with a single `#E11D48` accent. Everything works **100% offline on-device** — no account, no cloud sync requirement, no ads, and no tracking.

---

## Download (Android APK)

| Release | Package ID | ABIs | Size | Min / Target Android |
| :--- | :--- | :--- | :--- | :--- |
| **[Vid4.org v1.0.28](https://github.com/24avik/VID4.org/raw/main/releases/Vid4.org-release.apk)** *(Build 2029)* | `org.vid4.player` | `arm64-v8a`, `armeabi-v7a` | `35.9 MB` (`34.2 MiB`) | Android 7.0 (API 24) / API 36 |

**Checksums (verify after download)**
- **APK SHA-256:** `7e31f4de306998d19794c5078fb697f733cecd0e617c642e7f6b680758864b83`
- **Signing Cert:** `CN=Vid4.org, O=Vid4.org, C=IN` *(APK Signature Scheme v2)*
- **Cert SHA-256:** `66:77:A4:69:F3:40:56:F5:9E:CD:B4:5A:82:B6:6E:86:5E:66:5A:5B:B9:D0:50:A0:37:9F:C9:69:57:89:BA:16`

> **Tip:** To enable the floating **Dynamic Island** pill when music plays outside the app, open **Settings → Audio & Sound → Dynamic Island** (or tap the overlay icon in **Now Playing**) and grant **Display over other apps**.
>
> **Upgrade note:** If you previously installed an older *debug-signed* build of `org.vid4.player`, uninstall it once before installing this release-signed APK.

### What's New in v1.0.28
- **Universal cross-device Audio DSP** — rebuilt the libmpv filter chain to use strictly `equalizer` biquad nodes (the filter compiled into Android `libmpv.so`), eliminating the *"Audio effects disabled automatically for compatibility"* error across all Android devices.
- **Full sound controls everywhere** — Bass Boost, Surround stage voicing, Stereo Balance (channel-scoped on stereo+ tracks, skipped on mono), Nyquist-safe filtering for low sample-rate voice notes (`8–22 kHz`), native `volume` preamp & anti-clipping headroom (with `200%` boost), and native ReplayGain / multichannel downmix leveling, plus a transient per-track 5-band self-healing retry.
- **Much faster media & SAF scanning** — parallelized `MediaStore` + storage root scans, SQL-filtered `MediaStore.Files` queries, single-cursor SAF folder scanning, skipped thumbnail/cache directories, removed per-row `File.exists()` and blocking `MediaMetadataRetriever` crawl calls, batched Drift SQLite upserts with WAL mode + URI index, and capped Storage Cleanup header probes.
- **Gradle mirror hardening** — added Google's Maven Central mirror to subproject `buildscript` repositories and prioritized Flutter's engine repository ahead of Maven Central to avoid `HTTP 429` build failures.

### Previous highlights (`v1.0.27`)
- Camera-aligned 3-state Dynamic Island overlay, Audio Focus auto-pause, smooth deferred timeline scrubbing, Android **Open with** (`ACTION_VIEW`) integration, live Favorites sync, and auto-dismissing SnackBars.

---

## Features

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>Video Player</h3>
      <ul>
        <li><code>MP4</code>, <code>MKV</code>, <code>AVI</code>, <code>MOV</code>, <code>WebM</code>, <code>FLV</code>, <code>TS</code>, <code>M4V</code>, <code>3GP</code></li>
        <li>Speed <code>0.25x–4x</code>, A–B repeat, frame step, screenshots</li>
        <li>Embedded &amp; external subtitles (<code>SRT</code>, <code>ASS</code>, <code>SSA</code>, <code>VTT</code>) with delay sync</li>
        <li>Audio track switching, aspect ratios, screen lock, PiP &amp; mini-player</li>
        <li>Gestures: double-tap seek, swipe brightness/volume/seek, pinch zoom, long-press 2×</li>
        <li>Non-destructive real-time video enhancement presets &amp; sliders</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>Audio Player &amp; DSP</h3>
      <ul>
        <li><code>MP3</code>, <code>AAC</code>, <code>M4A</code>, <code>FLAC</code>, <code>WAV</code>, <code>OGG</code>, <code>Opus</code>, <code>WMA</code>, <code>ALAC</code>, <code>AIFF</code>, <code>AMR</code>, <code>APE</code></li>
        <li>Beginner sound modes (<em>Balanced, Extra Bass, Clear Voice, Music Plus, Cinema, Night</em>)</li>
        <li>10-band &amp; 20-band EQ, bass boost, surround, preamp, balance, crossfade, gapless</li>
        <li>Volume Boost up to <strong>200%</strong> with soft anti-clipping limiter</li>
        <li>Queue, LRC synced lyrics, sleep timer, lock-screen controls &amp; Dynamic Island</li>
        <li>Audio Focus auto-pause &amp; headphone disconnect protection</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>Library &amp; Storage</h3>
      <ul>
        <li>MediaStore (API 33/34+ partial-access aware), extension fallback &amp; SAF folder scanning</li>
        <li>Background thumbnail &amp; album art cache</li>
        <li>Home, Videos, Music, Folders, Playlists, History, Favorites &amp; Downloads</li>
        <li>Real device deletion with Recycle Bin &amp; Undo</li>
        <li>Junk, duplicate &amp; corrupted file cleanup scanner</li>
        <li>Android <strong>Open with</strong> support for videos &amp; music</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>Privacy &amp; Design</h3>
      <ul>
        <li>PIN-protected Private Folder (PBKDF2-HMAC-SHA256, <code>FLAG_SECURE</code>, auto-lock on exit)</li>
        <li>Private titles hidden in Dynamic Island &amp; notifications</li>
        <li>AMOLED Black, Dark Charcoal &amp; Light themes</li>
        <li>Smooth transitions &amp; compact-screen responsive layouts</li>
        <li>Local backup &amp; playlist export (no cloud required)</li>
      </ul>
    </td>
  </tr>
</table>

---

## Architecture

```text
VID4.org/
├── releases/
│   └── Vid4.org-release.apk              # Signed Android release APK (v1.0.28+2029)
├── app/                                  # Flutter 3.50 (Android + iOS)
│   ├── assets/images/vid4_logo.png       # Canonical Vid4.org app mark
│   ├── android/app/src/main/kotlin/org/vid4/player/
│   │   ├── MainActivity.kt               # MethodChannel, ACTION_VIEW intents & lifecycle
│   │   ├── DynamicIslandOverlay.kt       # Native floating Dynamic Island pill
│   │   ├── MediaPlaybackService.kt       # Foreground MediaSession & notification controls
│   │   ├── MediaStoreScanner.kt          # Scoped-storage + SAF media scanner
│   │   ├── ThumbnailGenerator.kt         # Video frame & album art disk cache
│   │   ├── MediaFileManager.kt           # Trash, restore & permanent delete bridge
│   │   ├── StorageCleanupScanner.kt      # Junk, duplicate & corrupted file detector
│   │   ├── SystemControlBridge.kt        # Brightness, volume, PiP & audio effects
│   │   └── MediaScanWorker.kt            # Periodic WorkManager background scan
│   ├── ios/Runner/                       # Swift bridge, Info.plist & app icons
│   ├── lib/
│   │   ├── core/                         # Theme, go_router, formats & formatters
│   │   ├── data/                         # Drift SQLite (14 tables), native bridge & services
│   │   ├── domain/models/                # DSP, video enhancement, gestures & PIN hashing
│   │   ├── state/                        # Riverpod providers & media_kit controllers
│   │   └── features/                     # Home, Videos, Music, Folders, Playlists, Vault,
│   │                                     # Players, Equalizer, Cleanup, Trash & Settings
│   └── test/                             # Unit & widget test suite (35 tests)
├── backend/                              # Optional standalone Go + MySQL API (not required)
│   ├── cmd/server/main.go
│   ├── migrations/001_initial_schema.sql
│   └── internal/                         # auth, config, httpapi, models & store
└── docker-compose.yml                    # Optional local MySQL 8.4 + Go API stack
```

### Local SQLite Database (Drift — 14 Tables)
`media_files` · `media_metadata` · `media_thumbnails` · `playback_history` · `playback_progress` · `playlists` · `playlist_items` · `favorites` · `hidden_folders` · `equalizer_presets` · `video_settings` · `audio_settings` · `scan_history` · `deleted_items`

---

## Build from Source

### Prerequisites
- Flutter **3.50+** (Dart 3.14+)
- Android SDK (`minSdk 24`, `compileSdk 37`, Java 17)
- For iOS: macOS with Xcode & CocoaPods

### Run & Test

```bash
git clone https://github.com/24avik/VID4.org.git
cd VID4.org/app

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

### Build a Signed Android Release APK

Release signing credentials are **never committed** to the repo. Copy `app/android/key.properties.example` to `app/android/key.properties` with your own keystore (or pass `VID4_KEYSTORE_*` environment variables — see [app/android/SIGNING.md](app/android/SIGNING.md)), then run:

```bash
flutter build apk --release --target-platform android-arm,android-arm64
```

### Optional Go + MySQL Backend

The offline media player **does not depend on the backend**. To run the optional standalone Go API locally:

```bash
docker compose up --build
```

Or in memory dev mode:

```bash
cd backend
go test -v ./...
MEDIAFLOW_STORAGE=memory go run ./cmd/server
```

---

## Contributing

Vid4.org is an open-source project and contributions are welcome!

1. Fork the repository and create a feature branch (`git checkout -b fix/my-improvement`).
2. Keep changes focused, preserve the minimal monochrome + `#E11D48` design language, and never commit secrets or keystores.
3. Run `flutter analyze` and `flutter test` inside `app/` before opening a pull request.
4. Found a bug or have an idea? Open an [Issue](https://github.com/24avik/VID4.org/issues).

---

## Platform Notes & Caveats

- **Storage access:** Android scoped storage (API 30–36+) and iOS sandboxing block scanning other apps' private folders. Use **All Files Access** (optional, user-initiated) or **Add Custom Folder** (SAF) for additional directories.
- **Codec support:** Container playback depends on the inner video/audio codec, bit depth, device decoder, and libmpv build; hardware acceleration falls back to software decoding automatically.
- **Dynamic Island overlay:** Android requires granting **Display over other apps** once. Some OEM ROMs (MIUI/HyperOS, ColorOS, One UI) may also require setting battery usage to **Unrestricted** to keep background overlays alive. Android places `TYPE_STATUS_BAR` above all non-system overlays, so the docked pill sits flush below the status bar for reliable tap handling.
- **Video enhancement:** Real-time rendering filters never alter the original media file on disk.
- **License:** No `LICENSE` file is attached yet — please add your preferred open-source license (for example, MIT or GPL-3.0) so others know exact reuse terms.

<div align="center">
  <sub>Made with Flutter &amp; libmpv · <strong>Vid4.org</strong></sub>
</div>
