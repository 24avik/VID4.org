package org.vid4.player

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.Locale
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

class MainActivity : FlutterActivity() {
    private val channelName = "org.vid4/native_media"
    private val permissionRequestCode = 9042
    private val notificationRequestCode = 9043
    private val deleteRequestCode = 9044
    private val executor = Executors.newFixedThreadPool(3)
    private val thumbExecutor = Executors.newFixedThreadPool(2)

    private lateinit var scanner: MediaStoreScanner
    private lateinit var thumbnails: ThumbnailGenerator
    private lateinit var systemControls: SystemControlBridge
    private lateinit var fileManager: MediaFileManager
    private lateinit var cleanupScanner: StorageCleanupScanner

    private var methodChannel: MethodChannel? = null
    private var previewIslandOverlay: DynamicIslandOverlay? = null
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingDeleteResult: MethodChannel.Result? = null
    private var pendingDeleteUris: List<String> = emptyList()
    private var notificationPromptedThisSession = false
    private val intentLock = Any()
    private var pendingExternalMedia: Map<String, Any?>? = null
    private var externalMediaListenerReady = false
    private var initialIntentHandled = false
    private val videoExtensions = setOf(
        "mp4", "mkv", "avi", "mov", "webm", "flv", "ts", "m4v", "3gp", "wmv", "mpeg", "mpg", "m2ts", "vob", "ogv",
    )
    private val audioExtensions = setOf(
        "mp3", "aac", "m4a", "flac", "wav", "ogg", "opus", "wma", "alac", "aiff", "amr", "ape", "oga", "mka",
    )
    @Volatile
    private var isDestroyedFlag = false

    private fun safeUi(action: () -> Unit) {
        if (isDestroyedFlag || isFinishing || isDestroyed) return
        runOnUiThread {
            if (isDestroyedFlag || isFinishing || isDestroyed) return@runOnUiThread
            try {
                action()
            } catch (_: Throwable) {}
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        isDestroyedFlag = false
        scanner = MediaStoreScanner(this)
        thumbnails = ThumbnailGenerator(this)
        systemControls = SystemControlBridge(this)
        fileManager = MediaFileManager(this)
        cleanupScanner = StorageCleanupScanner(this)

        try {
            val periodic = PeriodicWorkRequestBuilder<MediaScanWorker>(6, TimeUnit.HOURS).build()
            WorkManager.getInstance(this).enqueueUniquePeriodicWork(
                "vid4_periodic_scan",
                ExistingPeriodicWorkPolicy.KEEP,
                periodic,
            )
        } catch (_: Throwable) {}

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        methodChannel = channel

        if (!initialIntentHandled) {
            initialIntentHandled = true
            handleIncomingIntent(intent, notifyFlutter = false)
        }

        MediaPlaybackService.actionListener = { action, positionMs ->
            safeUi {
                val payload = mutableMapOf<String, Any?>(
                    "action" to action,
                    "mediaKind" to MediaPlaybackService.lastKind,
                )
                if (positionMs != null) {
                    payload["positionMs"] = positionMs
                }
                channel.invokeMethod("onMediaAction", payload)
            }
        }

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "consumePendingExternalMedia" -> {
                    val payload = synchronized(intentLock) {
                        externalMediaListenerReady = true
                        val current = pendingExternalMedia
                        pendingExternalMedia = null
                        current
                    }
                    result.success(payload)
                }
                "getPermissionState" -> result.success(scanner.getPermissionState())
                "requestMediaPermissions" -> requestNativePermissions(result, call.argument<String>("scope"))
                "requestNotificationPermission" -> requestNativePermissions(result, "notifications")
                "updateMediaNotification" -> {
                    // Never repeatedly request notification permission on every play/pause toggle;
                    // that causes Android Activity pause/resume loops that break playback.
                    MediaPlaybackService.update(
                        context = applicationContext,
                        title = call.argument<String>("title") ?: "Vid4.org",
                        subtitle = call.argument<String>("subtitle") ?: "",
                        isPlaying = call.argument<Boolean>("isPlaying") ?: false,
                        durationMs = (call.argument<Number>("durationMs") ?: 0).toLong(),
                        positionMs = (call.argument<Number>("positionMs") ?: 0).toLong(),
                        mediaKind = call.argument<String>("mediaKind") ?: "audio",
                        isPrivate = call.argument<Boolean>("isPrivate") ?: false,
                    )
                    result.success(true)
                }
                "hideMediaNotification" -> {
                    MediaPlaybackService.hide(applicationContext)
                    result.success(true)
                }
                "openAllFilesAccessSettings" -> {
                    openAllFilesSettings()
                    result.success(true)
                }
                "openAppSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                            data = Uri.fromParts("package", packageName, null)
                        }
                        startActivity(intent)
                    } catch (_: Throwable) {}
                    result.success(true)
                }
                "scanMedia" -> {
                    submitWorker {
                        try {
                            val report = scanner.scanAllMedia()
                            safeUi { result.success(report) }
                        } catch (e: Throwable) {
                            safeUi { result.error("SCAN_ERROR", e.message, null) }
                        }
                    }
                }
                "scanSafTree" -> {
                    val treeUri = call.argument<String>("treeUri") ?: ""
                    submitWorker {
                        try {
                            val items = if (treeUri.isNotEmpty()) scanner.scanSafTree(treeUri) else emptyList()
                            safeUi { result.success(items) }
                        } catch (e: Throwable) {
                            safeUi { result.error("SAF_ERROR", e.message, null) }
                        }
                    }
                }
                "moveToTrash" -> {
                    @Suppress("UNCHECKED_CAST")
                    val items = call.argument<List<Map<String, Any?>>>("items") ?: emptyList()
                    submitWorker {
                        try {
                            val res = fileManager.moveToTrash(items)
                            safeUi { result.success(res) }
                        } catch (e: Throwable) {
                            safeUi { result.error("TRASH_ERROR", e.message, null) }
                        }
                    }
                }
                "restoreFromTrash" -> {
                    val trashPath = call.argument<String>("trashPath") ?: ""
                    val originalUri = call.argument<String>("originalUri") ?: ""
                    submitWorker {
                        try {
                            val res = fileManager.restoreFromTrash(trashPath, originalUri)
                            safeUi { result.success(res) }
                        } catch (e: Throwable) {
                            safeUi { result.success(mapOf("success" to false, "error" to e.message)) }
                        }
                    }
                }
                "deleteTrashFile" -> {
                    val trashPath = call.argument<String>("trashPath") ?: ""
                    submitWorker {
                        val ok = try {
                            fileManager.deleteTrashFileOnly(trashPath)
                        } catch (_: Throwable) {
                            false
                        }
                        safeUi { result.success(ok) }
                    }
                }
                "deletePermanently" -> {
                    @Suppress("UNCHECKED_CAST")
                    val items = call.argument<List<Map<String, Any?>>>("items") ?: emptyList()
                    submitWorker {
                        try {
                            val res = fileManager.deletePermanently(items)
                            safeUi { result.success(res) }
                        } catch (e: Throwable) {
                            safeUi { result.error("DELETE_ERROR", e.message, null) }
                        }
                    }
                }
                "requestSystemDelete" -> {
                    val uriStrings = call.argument<List<String>>("contentUris") ?: emptyList()
                    launchSystemDeleteRequest(uriStrings, result)
                }
                "scanCleanup" -> {
                    @Suppress("UNCHECKED_CAST")
                    val indexed = call.argument<List<Map<String, Any?>>>("indexedMedia") ?: emptyList()
                    submitWorker {
                        try {
                            val report = cleanupScanner.scanCleanup(indexed)
                            safeUi { result.success(report) }
                        } catch (e: Throwable) {
                            safeUi { result.error("CLEANUP_ERROR", e.message, null) }
                        }
                    }
                }
                "deleteJunkTargets" -> {
                    val targets = call.argument<List<String>>("targets") ?: emptyList()
                    submitWorker {
                        try {
                            val res = cleanupScanner.deleteJunkTargets(targets)
                            safeUi { result.success(res) }
                        } catch (_: Throwable) {
                            safeUi { result.success(mapOf("bytesFreed" to 0L, "removedCount" to 0)) }
                        }
                    }
                }
                "resolvePlayablePath" -> {
                    val uriStr = call.argument<String>("uri") ?: ""
                    val contentUriStr = call.argument<String>("contentUri")
                    submitWorker {
                        val resolved = try {
                            resolvePlayablePath(uriStr, contentUriStr)
                        } catch (_: Throwable) {
                            uriStr.ifEmpty { contentUriStr ?: "" }
                        }
                        safeUi { result.success(resolved) }
                    }
                }
                "scheduleBackgroundScan" -> {
                    try {
                        val work = OneTimeWorkRequestBuilder<MediaScanWorker>().build()
                        WorkManager.getInstance(this).enqueue(work)
                    } catch (_: Throwable) {}
                    result.success(true)
                }
                "generateThumbnail" -> {
                    val uri = call.argument<String>("uri") ?: ""
                    val fallbackPath = call.argument<String>("fallbackPath")
                    val mediaType = call.argument<String>("mediaType") ?: "video"
                    val durationMs = (call.argument<Number>("durationMs"))?.toLong() ?: 0L
                    val force = call.argument<Boolean>("force") ?: false
                    try {
                        thumbExecutor.execute {
                            if (isDestroyedFlag || isFinishing || isDestroyed) return@execute
                            val path = try {
                                thumbnails.generateThumbnail(
                                    uriString = uri,
                                    mediaType = mediaType,
                                    fallbackPath = fallbackPath,
                                    durationMs = durationMs,
                                    force = force,
                                )
                            } catch (_: Throwable) {
                                null
                            }
                            safeUi { result.success(path) }
                        }
                    } catch (_: Throwable) {
                        safeUi { result.success(null) }
                    }
                }
                "setBrightness" -> {
                    try {
                        systemControls.setBrightness(call.argument<Double>("level") ?: 0.5)
                    } catch (_: Throwable) {}
                    result.success(true)
                }
                "getBrightness" -> result.success(systemControls.getBrightness())
                "setVolume" -> {
                    try {
                        systemControls.setVolume(call.argument<Double>("level") ?: 0.5)
                    } catch (_: Throwable) {}
                    result.success(true)
                }
                "getVolume" -> result.success(systemControls.getVolume())
                "enterPiP" -> {
                    val width = call.argument<Int>("width") ?: 16
                    val height = call.argument<Int>("height") ?: 9
                    result.success(systemControls.enterPictureInPicture(width, height))
                }
                "applyAudioEffects" -> {
                    try {
                        systemControls.applyAudioEffects(
                            sessionId = call.argument<Int>("sessionId") ?: 0,
                            enabled = call.argument<Boolean>("enabled") ?: false,
                            bassStrength = call.argument<Int>("bassStrength") ?: 0,
                            virtualizerStrength = call.argument<Int>("virtualizerStrength") ?: 0,
                        )
                    } catch (_: Throwable) {}
                    result.success(true)
                }
                "setSecureScreen" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    safeUi {
                        if (enabled) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                    }
                    result.success(true)
                }
                "hasOverlayPermission" -> {
                    val granted = Build.VERSION.SDK_INT < Build.VERSION_CODES.M ||
                        Settings.canDrawOverlays(this)
                    result.success(granted)
                }
                "requestOverlayPermission" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName"),
                            )
                            startActivity(intent)
                        }
                        result.success(true)
                    } catch (_: Throwable) {
                        result.success(false)
                    }
                }
                "setDynamicIslandEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    MediaPlaybackService.setDynamicIslandEnabled(applicationContext, enabled)
                    result.success(true)
                }
                "getDynamicIslandEnabled" -> {
                    val enabled = getSharedPreferences(MediaPlaybackService.PREFS_NAME, MODE_PRIVATE)
                        .getBoolean(MediaPlaybackService.PREF_DYNAMIC_ISLAND, true)
                    result.success(enabled)
                }
                "setDynamicIslandDockEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    MediaPlaybackService.setDynamicIslandDockEnabled(applicationContext, enabled)
                    result.success(true)
                }
                "previewDynamicIsland" -> {
                    val title = call.argument<String>("title") ?: "Vid4.org"
                    val subtitle = call.argument<String>("subtitle") ?: "Dynamic Island preview"
                    val dockEnabled = getSharedPreferences(MediaPlaybackService.PREFS_NAME, MODE_PRIVATE)
                        .getBoolean(MediaPlaybackService.PREF_ISLAND_DOCK, true)
                    safeUi {
                        val preview = previewIslandOverlay ?: DynamicIslandOverlay(
                            context = applicationContext,
                            onAction = { action, posMs ->
                                val payload = mutableMapOf<String, Any?>(
                                    "action" to action,
                                    "mediaKind" to MediaPlaybackService.lastKind,
                                )
                                if (posMs != null) payload["positionMs"] = posMs
                                methodChannel?.invokeMethod("onMediaAction", payload)
                            },
                            onDismiss = {},
                        ).also { previewIslandOverlay = it }
                        if (preview.canDrawOverlays()) {
                            preview.showOrUpdate(
                                title = title,
                                subtitle = subtitle,
                                isPlaying = true,
                                durationMs = 210_000L,
                                positionMs = 42_000L,
                                mediaKind = "audio",
                                dockEnabled = dockEnabled,
                                previewOnly = true,
                            )
                        }
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun submitWorker(block: () -> Unit) {
        if (isDestroyedFlag || executor.isShutdown) return
        try {
            executor.execute(block)
        } catch (_: Throwable) {}
    }

    private fun launchSystemDeleteRequest(uriStrings: List<String>, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R || uriStrings.isEmpty()) {
            result.success(false)
            return
        }
        try {
            val uris = uriStrings.mapNotNull {
                try {
                    Uri.parse(it)
                } catch (_: Throwable) {
                    null
                }
            }
            if (uris.isEmpty()) {
                result.success(false)
                return
            }
            pendingDeleteResult?.success(false)
            pendingDeleteResult = result
            pendingDeleteUris = uriStrings
            val pi = MediaStore.createDeleteRequest(contentResolver, uris)
            startIntentSenderForResult(pi.intentSender, deleteRequestCode, null, 0, 0, 0)
        } catch (_: Throwable) {
            pendingDeleteResult = null
            result.success(false)
        }
    }

    @Deprecated("Deprecated in Android Activity API, kept for FlutterActivity compatibility")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == deleteRequestCode) {
            val cb = pendingDeleteResult
            pendingDeleteResult = null
            pendingDeleteUris = emptyList()
            cb?.success(resultCode == Activity.RESULT_OK)
        }
    }

    private fun ensureNotificationPermission(force: Boolean = false) {
        if (!force && notificationPromptedThisSession) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                this,
                android.Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) {
                notificationPromptedThisSession = true
                try {
                    ActivityCompat.requestPermissions(
                        this,
                        arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),
                        notificationRequestCode,
                    )
                } catch (_: Throwable) {}
            }
        }
    }

    private fun requestNativePermissions(result: MethodChannel.Result, scope: String? = null) {
        val state = scanner.getPermissionState()
        val perms = when (scope) {
            "video" -> when {
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE -> arrayOf(
                    android.Manifest.permission.READ_MEDIA_VIDEO,
                    android.Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED,
                )
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> arrayOf(
                    android.Manifest.permission.READ_MEDIA_VIDEO,
                )
                else -> arrayOf(android.Manifest.permission.READ_EXTERNAL_STORAGE)
            }
            "audio" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                arrayOf(android.Manifest.permission.READ_MEDIA_AUDIO)
            } else {
                arrayOf(android.Manifest.permission.READ_EXTERNAL_STORAGE)
            }
            "notifications" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                arrayOf(android.Manifest.permission.POST_NOTIFICATIONS)
            } else {
                result.success(state)
                return
            }
            else -> when {
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE -> arrayOf(
                    android.Manifest.permission.READ_MEDIA_VIDEO,
                    android.Manifest.permission.READ_MEDIA_AUDIO,
                    android.Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED,
                    android.Manifest.permission.POST_NOTIFICATIONS,
                )
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> arrayOf(
                    android.Manifest.permission.READ_MEDIA_VIDEO,
                    android.Manifest.permission.READ_MEDIA_AUDIO,
                    android.Manifest.permission.POST_NOTIFICATIONS,
                )
                else -> arrayOf(
                    android.Manifest.permission.READ_EXTERNAL_STORAGE,
                )
            }
        }
        val alreadyGranted = when (scope) {
            "video" -> state["hasFullVideoAccess"] == true
            "audio" -> state["hasAudioAccess"] == true
            "notifications" -> state["hasNotificationAccess"] == true
            else -> state["hasFullVideoAccess"] == true &&
                state["hasAudioAccess"] == true &&
                state["hasNotificationAccess"] == true
        }
        if (alreadyGranted) {
            result.success(state)
            return
        }
        pendingPermissionResult?.let {
            try {
                it.success(state)
            } catch (_: Throwable) {}
        }
        pendingPermissionResult = result
        try {
            ActivityCompat.requestPermissions(this, perms, permissionRequestCode)
        } catch (_: Throwable) {
            pendingPermissionResult = null
            result.success(state)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == permissionRequestCode || requestCode == notificationRequestCode) {
            val cb = pendingPermissionResult
            pendingPermissionResult = null
            if (cb != null) {
                try {
                    cb.success(scanner.getPermissionState())
                } catch (_: Throwable) {}
            }
        }
    }

    private fun openAllFilesSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                val intent = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
                return
            } catch (_: Throwable) {}
            try {
                startActivity(Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION))
                return
            } catch (_: Throwable) {}
        }
        try {
            val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.fromParts("package", packageName, null)
            }
            startActivity(fallback)
        } catch (_: Throwable) {}
    }

    override fun onStart() {
        super.onStart()
        MediaPlaybackService.setAppForeground(applicationContext, true)
    }

    override fun onStop() {
        previewIslandOverlay?.hide()
        MediaPlaybackService.setAppForeground(applicationContext, false)
        super.onStop()
    }

    // Handle ACTION_VIEW content:// and file:// intents through our MethodChannel rather than
    // letting FlutterActivity forward them as GoRouter routes (which causes "Page Not Found").
    override fun shouldHandleDeeplinking(): Boolean = false

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val openKind = intent.getStringExtra("openKind")
        if (openKind == "audio" || openKind == "video") {
            intent.removeExtra("openKind")
            safeUi {
                methodChannel?.invokeMethod("onOpenPlayer", mapOf("kind" to openKind))
            }
            return
        }
        handleIncomingIntent(intent, notifyFlutter = true)
    }

    private fun handleIncomingIntent(incoming: Intent?, notifyFlutter: Boolean) {
        if (incoming == null || incoming.action != Intent.ACTION_VIEW) return
        val data = incoming.data ?: return
        val scheme = data.scheme?.lowercase(Locale.US) ?: return
        if (scheme != "content" && scheme != "file") return

        if (scheme == "content" && (incoming.flags and Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION) != 0) {
            try {
                contentResolver.takePersistableUriPermission(
                    data,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION,
                )
            } catch (_: Throwable) {}
        }

        val explicitMime = incoming.type?.lowercase(Locale.US)
        submitWorker {
            val payload = extractExternalMedia(data, explicitMime) ?: return@submitWorker
            val shouldPush = synchronized(intentLock) {
                if (externalMediaListenerReady) {
                    true
                } else {
                    pendingExternalMedia = payload
                    false
                }
            }
            if (shouldPush) {
                safeUi {
                    methodChannel?.invokeMethod("onExternalMedia", payload)
                }
            }
        }
    }

    private fun isSafeLocalFile(file: File): Boolean {
        return try {
            val canonical = file.canonicalPath
            val appData = applicationInfo.dataDir
            if (canonical.startsWith(appData) ||
                canonical.startsWith("/data/data/$packageName") ||
                canonical.startsWith("/proc/") ||
                canonical.startsWith("/sys/")
            ) {
                false
            } else {
                file.isFile && file.exists() && file.canRead()
            }
        } catch (_: Throwable) {
            false
        }
    }

    private fun extractExternalMedia(uri: Uri, explicitMime: String?): Map<String, Any?>? {
        val scheme = uri.scheme?.lowercase(Locale.US) ?: return null
        var normalizedUri = uri.toString()
        var displayName = ""
        var fileSize = 0L
        var folderName = "External"

        if (scheme == "content") {
            val auth = uri.authority ?: ""
            if (auth.startsWith(packageName)) return null
            try {
                contentResolver.query(
                    uri,
                    arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE),
                    null,
                    null,
                    null,
                )?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val nameIdx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (nameIdx >= 0 && !cursor.isNull(nameIdx)) {
                            displayName = cursor.getString(nameIdx) ?: ""
                        }
                        val sizeIdx = cursor.getColumnIndex(OpenableColumns.SIZE)
                        if (sizeIdx >= 0 && !cursor.isNull(sizeIdx)) {
                            fileSize = cursor.getLong(sizeIdx).coerceAtLeast(0L)
                        }
                    }
                }
            } catch (_: Throwable) {}
            if (auth.contains("whatsapp")) {
                folderName = "WhatsApp"
            } else if (auth.contains("telegram")) {
                folderName = "Telegram"
            } else if (auth.contains("downloads")) {
                folderName = "Downloads"
            }
        } else if (scheme == "file") {
            val rawPath = uri.path ?: return null
            val f = File(rawPath)
            if (!isSafeLocalFile(f)) return null
            normalizedUri = f.canonicalPath
            displayName = f.name
            fileSize = f.length().coerceAtLeast(0L)
            folderName = f.parentFile?.name?.takeIf { it.isNotBlank() } ?: "Storage"
        } else {
            return null
        }

        if (displayName.isBlank()) {
            displayName = uri.lastPathSegment?.substringAfterLast('/')?.takeIf { it.isNotBlank() }
                ?: "Media File"
        }

        val ext = displayName.substringAfterLast('.', "").lowercase(Locale.US)
        val mime = (explicitMime?.takeIf { it.isNotBlank() && it != "*/*" && it != "application/octet-stream" }
            ?: try { contentResolver.getType(uri)?.lowercase(Locale.US) } catch (_: Throwable) { null }
            ?: "")

        val mediaType = resolveMediaType(mime, ext) ?: return null
        val title = displayName.substringBeforeLast('.').ifBlank { displayName }

        return mapOf(
            "uri" to normalizedUri,
            "mediaType" to mediaType,
            "fileName" to displayName,
            "title" to title,
            "format" to ext.ifBlank { mime.substringAfter('/', "").substringBefore(';') },
            "mimeType" to mime,
            "fileSize" to fileSize,
            "durationMs" to 0L,
            "width" to 0,
            "height" to 0,
            "folderName" to folderName,
        )
    }

    private fun resolveMediaType(mime: String, ext: String): String? {
        if (mime.startsWith("video/")) return "video"
        if (mime.startsWith("audio/")) return "audio"
        if (ext in videoExtensions) return "video"
        if (ext in audioExtensions) return "audio"
        return when (mime) {
            "application/x-matroska",
            "application/mkv",
            "application/mp4",
            "application/x-extension-mp4",
            "application/x-quicktimeplayer",
            "application/vnd.rn-realmedia",
            "application/vnd.3gpp",
            -> "video"
            "application/ogg",
            "application/x-ogg",
            "application/x-flac",
            -> "audio"
            else -> null
        }
    }

    private fun resolvePlayablePath(uriStr: String, contentUriStr: String?): String {
        if (uriStr.startsWith("http://") || uriStr.startsWith("https://")) return uriStr
        if (uriStr.startsWith("file://")) {
            try {
                val parsedPath = Uri.parse(uriStr).path
                if (!parsedPath.isNullOrBlank()) {
                    val f = File(parsedPath)
                    if (isSafeLocalFile(f)) return f.canonicalPath
                }
            } catch (_: Throwable) {}
        }
        if (uriStr.startsWith("/")) {
            val f = File(uriStr)
            if (f.exists() && f.canRead()) return uriStr
        }
        val candidates = listOfNotNull(
            uriStr.takeIf { it.startsWith("content://") },
            contentUriStr?.takeIf { it.startsWith("content://") },
        )
        for (candidate in candidates) {
            try {
                val parsed = Uri.parse(candidate)
                val auth = parsed.authority ?: ""
                if (auth.startsWith(packageName)) continue
                val pfd = contentResolver.openFileDescriptor(parsed, "r")
                if (pfd != null) {
                    val fd = pfd.detachFd()
                    return "fd://$fd"
                }
            } catch (_: Throwable) {}
        }
        return uriStr.ifEmpty { contentUriStr ?: "" }
    }

    override fun onDestroy() {
        isDestroyedFlag = true
        previewIslandOverlay?.release()
        previewIslandOverlay = null
        pendingPermissionResult = null
        pendingDeleteResult = null
        synchronized(intentLock) {
            externalMediaListenerReady = false
            pendingExternalMedia = null
        }
        MediaPlaybackService.actionListener = null
        systemControls.release()
        executor.shutdownNow()
        thumbExecutor.shutdownNow()
        super.onDestroy()
    }
}
