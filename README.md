# MediaFlow

Professional offline-first **Flutter (Android + iOS)** Video & Audio Player with a **SQLite (Drift)** on-device database, native **Kotlin/Swift** storage & thumbnail bridges, and an optional **Go + MySQL** REST backend for cloud playlist/preference sync and backup metadata.

> Local playback and media indexing never depend on the Go server or an internet connection. Media files are never uploaded to MySQL.

---

## Architecture

```
mediaflow/
├── docker-compose.yml              # MySQL 8.4 + Go API local stack
├── backend/                        # Go REST API + MySQL schema
│   ├── cmd/server/main.go          # HTTP server with graceful shutdown
│   ├── migrations/001_initial_schema.sql
│   ├── internal/
│   │   ├── auth/                   # bcrypt + HS256 JWT
│   │   ├── config/                 # env config
│   │   ├── httpapi/                # REST endpoints + integration tests
│   │   ├── models/                 # DTOs
│   │   └── store/                  # MySQL & Memory Store implementations
│   ├── Dockerfile
│   └── .env.example
└── app/                            # Flutter 3.50 (Android + iOS)
    ├── android/app/src/main/kotlin/com/mediaflow/mediaflow/
    │   ├── MainActivity.kt         # MethodChannel bridge + WorkManager scheduling
    │   ├── MediaStoreScanner.kt    # API 33/34 partial-permission aware scanner
    │   ├── ThumbnailGenerator.kt   # Video frame & embedded album art cache
    │   ├── SystemControlBridge.kt  # Brightness, volume, PiP, AudioEffect
    │   └── MediaScanWorker.kt      # Background indexing worker
    ├── ios/Runner/
    │   ├── Info.plist              # Photos/Apple Music usage, audio BG mode, Files
    │   ├── AppDelegate.swift       # MethodChannel registration
    │   └── MediaFlowBridge.swift   # Documents/Files scanner, AVAssetImageGenerator, brightness
    └── lib/
        ├── core/                   # AMOLED Violet theme, go_router, formats, formatters
        ├── data/                   # Drift SQLite (13 tables), MethodChannel, scanner, backup, sync client
        ├── domain/models/          # VideoEnhancement, AudioDspSettings, GestureSettings, PIN helper
        ├── state/                  # Riverpod 3 providers & media_kit video/audio controllers
        └── features/               # Home, Videos, Music, Folders, Playlists, Vault, Players, EQ, Settings
```

---

## Database Schema

### Local SQLite (Drift — `lib/data/database/app_database.dart`)
All 13 tables: `media_files`, `media_metadata`, `media_thumbnails`, `playback_history`, `playback_progress`, `playlists`, `playlist_items`, `favorites`, `hidden_folders`, `equalizer_presets`, `video_settings`, `audio_settings`, `scan_history`.

### Server MySQL (`backend/migrations/001_initial_schema.sql`)
All 5 tables: `users`, `user_devices`, `cloud_playlists`, `synced_preferences`, `backup_metadata`.

---

## Running the Go + MySQL Backend

```bash
cd mediaflow
docker compose up --build
```

Or run locally without MySQL (in-memory dev mode) / run tests:

```bash
cd mediaflow/backend
go test -v ./...
MEDIAFLOW_STORAGE=memory go run ./cmd/server
```

REST Endpoints:
- `GET /healthz`
- `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`
- `GET /api/v1/devices`, `POST /api/v1/devices`, `DELETE /api/v1/devices/{id}`
- `GET /api/v1/playlists`, `PUT /api/v1/playlists/{clientId}`, `POST /api/v1/playlists/sync`, `DELETE /api/v1/playlists/{clientId}`
- `GET /api/v1/preferences`, `PUT /api/v1/preferences/{key}`
- `GET /api/v1/backups`, `POST /api/v1/backups`, `GET /api/v1/backups/{id}`, `DELETE /api/v1/backups/{id}`

---

## Running the Flutter App (Android + iOS)

```bash
cd mediaflow/app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```

For iOS builds, open `app/ios/Runner.xcworkspace` on macOS with Xcode and run `pod install` (required for `media_kit` / `permission_handler` CocoaPods).

---

## Technical Caveats & Platform Reality

- **Storage permissions & sandboxing**: Android scoped storage (API 30–34+) and iOS app sandboxing prevent scanning other apps' private containers (e.g. private app-data paths). MediaFlow transparently lists restricted/inaccessible locations and provides Storage Access Framework / Files picker access for user-selected folders.
- **Codec compatibility**: Container support (MP4, MKV, AVI, FLAC, APE, etc.) depends on internal codec, bit depth, device hardware decoder, and libmpv build. Hardware acceleration (`auto-safe`) falls back to software decoding automatically.
- **Video enhancement**: Real-time `ColorFilter` matrix + libmpv rendering properties (`brightness`, `contrast`, `saturation`, `hue`, `gamma`, `sharpen`, `tone-mapping`) never modify original source files. True AI upscaling / HDR conversion are not performed by basic color filters.
- **iOS programmatic volume & PiP**: iOS restricts direct programmatic system volume adjustment outside `MPVolumeView`; the gesture controller automatically falls back to libmpv player volume gain when native volume control returns `false`.
- **Android Emulator sync URL**: Settings defaults to `http://10.0.2.2:8080` (Android emulator loopback). On iOS Simulator or physical devices, update the Server URL in Settings → Cloud Sync.
