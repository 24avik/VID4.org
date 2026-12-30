package org.vid4.player

import android.content.ContentUris
import android.content.Context
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import android.provider.MediaStore
import androidx.core.content.ContextCompat
import androidx.documentfile.provider.DocumentFile
import java.io.File
import java.util.Locale
import java.util.concurrent.Callable
import java.util.concurrent.Executors

/**
 * High-speed media scanner covering ALL accessible Android storage locations:
 * 1. MediaStore.Video.Media & MediaStore.Audio.Media (all volumes including SD cards)
 * 2. SQL-filtered MediaStore.Files extension fallback (only pulls media rows over Binder IPC)
 * 3. Direct storage crawl skipping thumbnails/caches/Android/data/Android/obb without blocking
 *    on synchronous MediaMetadataRetriever calls
 * 4. Fast single-cursor SAF tree scanner (with DocumentFile fallback for unusual providers)
 *
 * Independent queries run concurrently so large libraries index in a fraction of a second.
 */
class MediaStoreScanner(private val context: Context) {

    private val videoExtensions = setOf(
        "mp4", "mkv", "avi", "mov", "webm", "flv", "ts", "m4v", "3gp", "wmv", "mpeg", "mpg", "m2ts",
    )
    private val audioExtensions = setOf(
        "mp3", "aac", "m4a", "flac", "wav", "ogg", "opus", "wma", "alac", "aiff", "amr", "ape",
    )
    private val skipDirNames = setOf(
        ".thumbnails",
        ".trash",
        ".trashed",
        "lost.dir",
        "code_cache",
        "cache",
        ".cache",
        "stickers",
        "whatsapp stickers",
        "telegram stickers",
        ".statuses",
    )

    fun getPermissionState(): Map<String, Any> {
        val allFiles = hasAllFilesAccess()
        val videoFull = allFiles || hasFullVideoPermission()
        val audioFull = allFiles || hasFullAudioPermission()
        val partialVisual = !allFiles && isPartialVisualAccessGranted()
        val notifGranted = hasNotificationAccess()
        return mapOf(
            "hasVideoAccess" to (videoFull || partialVisual),
            "hasFullVideoAccess" to videoFull,
            "hasAudioAccess" to audioFull,
            "hasAllFilesAccess" to allFiles,
            "isPartialAccess" to partialVisual,
            "hasNotificationAccess" to notifGranted,
            "sdkInt" to Build.VERSION.SDK_INT,
        )
    }

    fun hasNotificationAccess(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                context, android.Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    fun hasAllFilesAccess(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Environment.isExternalStorageManager()
        } else {
            hasFullVideoPermission() && hasFullAudioPermission()
        }
    }

    fun hasFullVideoPermission(): Boolean {
        return when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> {
                ContextCompat.checkSelfPermission(
                    context, android.Manifest.permission.READ_MEDIA_VIDEO
                ) == PackageManager.PERMISSION_GRANTED
            }
            else -> {
                ContextCompat.checkSelfPermission(
                    context, android.Manifest.permission.READ_EXTERNAL_STORAGE
                ) == PackageManager.PERMISSION_GRANTED
            }
        }
    }

    fun hasFullAudioPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                context, android.Manifest.permission.READ_MEDIA_AUDIO
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            ContextCompat.checkSelfPermission(
                context, android.Manifest.permission.READ_EXTERNAL_STORAGE
            ) == PackageManager.PERMISSION_GRANTED
        }
    }

    fun isPartialVisualAccessGranted(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return false
        val fullVideo = hasFullVideoPermission()
        val selectedOnly = ContextCompat.checkSelfPermission(
            context,
            android.Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED
        ) == PackageManager.PERMISSION_GRANTED
        return !fullVideo && selectedOnly
    }

    fun scanAllMedia(): Map<String, Any> {
        val inaccessible = mutableListOf<Map<String, String>>()
        val allFiles = hasAllFilesAccess()
        val hasVideo = allFiles || hasFullVideoPermission() || isPartialVisualAccessGranted()
        val hasAudio = allFiles || hasFullAudioPermission()
        val partialAccess = !allFiles && isPartialVisualAccessGranted()

        if (!hasVideo) {
            inaccessible.add(
                mapOf(
                    "location" to "Device Videos",
                    "reason" to "Allow Video access to show videos from your device.",
                )
            )
        }
        if (!hasAudio) {
            inaccessible.add(
                mapOf(
                    "location" to "Device Music & Audio",
                    "reason" to "Allow Audio access to show music and recordings.",
                )
            )
        }

        var videoItems: List<Map<String, Any?>> = emptyList()
        var audioItems: List<Map<String, Any?>> = emptyList()
        var fallbackItems: List<Map<String, Any?>> = emptyList()
        var walkItems: List<Map<String, Any?>> = emptyList()

        if (hasVideo || hasAudio) {
            val pool = Executors.newFixedThreadPool(3)
            try {
                val vidFuture = if (hasVideo) {
                    pool.submit(Callable {
                        safeCollect("MediaStore Videos") { queryVideos() }
                    })
                } else null

                val audFuture = if (hasAudio) {
                    pool.submit(Callable {
                        safeCollect("MediaStore Audio") { queryAudio() }
                    })
                } else null

                val filesFuture = pool.submit(Callable {
                    safeCollect("Extended Media Index") {
                        queryFilesFallback(includeVideo = hasVideo, includeAudio = hasAudio)
                    }
                })

                val walkFuture = pool.submit(Callable {
                    safeCollect("Device Storage Folders") {
                        val crawled = mutableListOf<Map<String, Any?>>()
                        for (root in storageRoots()) {
                            walkDirectory(
                                dir = root,
                                includeVideo = hasVideo,
                                includeAudio = hasAudio,
                                allowHidden = allFiles,
                                depth = 0,
                                maxDepth = 8,
                                out = crawled,
                            )
                        }
                        crawled
                    }
                })

                vidFuture?.get()?.let { (items, err) ->
                    videoItems = items
                    if (err != null) inaccessible.add(err)
                }
                audFuture?.get()?.let { (items, err) ->
                    audioItems = items
                    if (err != null) inaccessible.add(err)
                }
                filesFuture.get().let { (items, err) ->
                    fallbackItems = items
                    if (err != null) inaccessible.add(err)
                }
                walkFuture.get().let { (items, err) ->
                    walkItems = items
                    if (err != null) inaccessible.add(err)
                }
            } finally {
                pool.shutdownNow()
            }
        }

        // Merge deterministically: rich MediaStore Video/Audio rows first, then filtered
        // MediaStore.Files rows, then direct filesystem crawl entries.
        val items = ArrayList<Map<String, Any?>>(
            videoItems.size + audioItems.size + fallbackItems.size / 2
        )
        val seenPaths = HashSet<String>(videoItems.size + audioItems.size + 64)
        val seenContentUris = HashSet<String>(videoItems.size + audioItems.size + 64)

        fun addIfNew(entry: Map<String, Any?>) {
            val uri = (entry["uri"] as? String ?: "").trim()
            val cUri = (entry["contentUri"] as? String ?: "").trim()
            val pathKey = if (uri.startsWith("/")) uri.lowercase(Locale.ROOT) else ""
            val contentKey = if (cUri.isNotEmpty()) cUri.lowercase(Locale.ROOT) else ""
            val fallbackKey = if (pathKey.isEmpty() && contentKey.isEmpty()) {
                "${entry["fileName"]}:${entry["fileSize"]}".lowercase(Locale.ROOT)
            } else ""

            if (pathKey.isNotEmpty() && seenPaths.contains(pathKey)) return
            if (contentKey.isNotEmpty() && seenContentUris.contains(contentKey)) return
            if (fallbackKey.isNotEmpty() && !seenPaths.add(fallbackKey)) return

            if (pathKey.isNotEmpty()) seenPaths.add(pathKey)
            if (contentKey.isNotEmpty()) seenContentUris.add(contentKey)
            items.add(entry)
        }

        for (entry in videoItems) addIfNew(entry)
        for (entry in audioItems) addIfNew(entry)
        for (entry in fallbackItems) addIfNew(entry)
        for (entry in walkItems) addIfNew(entry)

        if (!allFiles && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            inaccessible.add(
                mapOf(
                    "location" to "Other hidden folders & unindexed files",
                    "reason" to "Optional: enable All Files Access in Settings or use Add Folder to scan extra locations.",
                )
            )
        }

        return mapOf(
            "items" to items,
            "inaccessibleLocations" to inaccessible,
            "isPartialAccess" to partialAccess,
            "hasAllFilesAccess" to allFiles,
            "hasVideoAccess" to hasVideo,
            "hasAudioAccess" to hasAudio,
            "scannedAtMs" to System.currentTimeMillis(),
        )
    }

    /** Scans a user-selected Android Storage Access Framework (SAF) tree URI recursively. */
    fun scanSafTree(treeUriString: String): List<Map<String, Any?>> {
        val treeUri = Uri.parse(treeUriString)
        val rootDocId = try {
            DocumentsContract.getTreeDocumentId(treeUri)
        } catch (_: Throwable) {
            null
        }
        val found = mutableListOf<Map<String, Any?>>()
        if (rootDocId != null) {
            val ok = walkSafFast(treeUri, rootDocId, baseNameOf(rootDocId).ifEmpty { "Selected Folder" }, 0, 6, found)
            if (ok) return found
            found.clear()
        }
        val root = DocumentFile.fromTreeUri(context, treeUri) ?: return emptyList()
        walkDocumentFile(root, root.name ?: "Selected Folder", 0, 6, found)
        return found
    }

    /**
     * Queries each SAF directory with a single ContentResolver.query() instead of
     * DocumentFile.listFiles(), avoiding 4–5 Binder IPC round-trips per file.
     */
    private fun walkSafFast(
        treeUri: Uri,
        parentDocId: String,
        folderLabel: String,
        depth: Int,
        maxDepth: Int,
        out: MutableList<Map<String, Any?>>,
    ): Boolean {
        if (depth > maxDepth) return true
        val childrenUri = try {
            DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, parentDocId)
        } catch (_: Throwable) {
            return false
        }
        val projection = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_SIZE,
            DocumentsContract.Document.COLUMN_LAST_MODIFIED,
        )
        val subDirs = mutableListOf<Pair<String, String>>()
        val queried = try {
            context.contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
                val idCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DOCUMENT_ID)
                val nameCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
                val mimeCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_MIME_TYPE)
                val sizeCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_SIZE)
                val modCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_LAST_MODIFIED)

                while (cursor.moveToNext()) {
                    if (idCol < 0 || nameCol < 0) continue
                    val docId = cursor.getString(idCol) ?: continue
                    val name = cursor.getString(nameCol) ?: continue
                    val mime = if (mimeCol >= 0 && !cursor.isNull(mimeCol)) cursor.getString(mimeCol) ?: "" else ""

                    if (mime == DocumentsContract.Document.MIME_TYPE_DIR) {
                        val lowerName = name.lowercase(Locale.ROOT)
                        if (name.startsWith(".") || skipDirNames.contains(lowerName)) continue
                        subDirs.add(docId to name)
                        continue
                    }

                    val ext = extensionOf(name)
                    val mediaType = when {
                        videoExtensions.contains(ext) || mime.startsWith("video/") -> "video"
                        audioExtensions.contains(ext) || mime.startsWith("audio/") -> "audio"
                        else -> continue
                    }
                    val size = if (sizeCol >= 0 && !cursor.isNull(sizeCol)) cursor.getLong(sizeCol) else 0L
                    if (size <= 0L) continue
                    val modMs = if (modCol >= 0 && !cursor.isNull(modCol)) cursor.getLong(modCol) else 0L
                    val docUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, docId).toString()

                    out.add(
                        mapOf(
                            "externalId" to "saf_${docUri.hashCode().toUInt()}_$size",
                            "uri" to docUri,
                            "contentUri" to docUri,
                            "mediaType" to mediaType,
                            "fileName" to name,
                            "title" to titleOf(name),
                            "format" to ext,
                            "mimeType" to mime.ifEmpty { "$mediaType/$ext" },
                            "folderPath" to childrenUri.toString(),
                            "folderName" to folderLabel,
                            "fileSize" to size,
                            "durationMs" to 0L,
                            "width" to 0,
                            "height" to 0,
                            "dateModifiedMs" to modMs,
                            "dateAddedMs" to modMs,
                        )
                    )
                }
                true
            } ?: false
        } catch (_: Throwable) {
            return false
        }
        if (!queried) return false

        for ((subId, subName) in subDirs) {
            walkSafFast(treeUri, subId, subName, depth + 1, maxDepth, out)
        }
        return true
    }

    private fun walkDocumentFile(
        dir: DocumentFile,
        folderLabel: String,
        depth: Int,
        maxDepth: Int,
        out: MutableList<Map<String, Any?>>,
    ) {
        if (depth > maxDepth) return
        val children = try {
            dir.listFiles()
        } catch (_: Throwable) {
            return
        }
        for (child in children) {
            val name = child.name ?: continue
            if (child.isDirectory) {
                if (name.startsWith(".") || skipDirNames.contains(name.lowercase(Locale.ROOT))) continue
                walkDocumentFile(child, name, depth + 1, maxDepth, out)
            } else {
                val ext = extensionOf(name)
                val mediaType = when {
                    videoExtensions.contains(ext) -> "video"
                    audioExtensions.contains(ext) -> "audio"
                    else -> continue
                }
                if (!child.isFile) continue
                val size = child.length()
                if (size <= 0L) continue
                val uriStr = child.uri.toString()
                val modMs = child.lastModified()
                out.add(
                    mapOf(
                        "externalId" to "saf_${uriStr.hashCode().toUInt()}_$size",
                        "uri" to uriStr,
                        "contentUri" to uriStr,
                        "mediaType" to mediaType,
                        "fileName" to name,
                        "title" to titleOf(name),
                        "format" to ext,
                        "mimeType" to (child.type ?: "$mediaType/$ext"),
                        "folderPath" to dir.uri.toString(),
                        "folderName" to folderLabel,
                        "fileSize" to size,
                        "durationMs" to 0L,
                        "width" to 0,
                        "height" to 0,
                        "dateModifiedMs" to modMs,
                        "dateAddedMs" to modMs,
                    )
                )
            }
        }
    }

    private fun safeCollect(
        label: String,
        block: () -> List<Map<String, Any?>>,
    ): Pair<List<Map<String, Any?>>, Map<String, String>?> {
        return try {
            block() to null
        } catch (_: SecurityException) {
            emptyList<Map<String, Any?>>() to mapOf(
                "location" to label,
                "reason" to "Permission required to read $label.",
            )
        } catch (e: Throwable) {
            emptyList<Map<String, Any?>>() to mapOf(
                "location" to label,
                "reason" to (e.message ?: "Unable to query $label"),
            )
        }
    }

    private fun storageRoots(): List<File> {
        val roots = LinkedHashSet<File>()
        try {
            val primary = Environment.getExternalStorageDirectory()
            if (primary != null && primary.exists() && primary.canRead()) {
                roots.add(primary)
            }
        } catch (_: Throwable) {}

        // Detect removable SD cards / secondary volumes via externalFilesDirs ancestor.
        try {
            for (extDir in context.getExternalFilesDirs(null)) {
                if (extDir == null) continue
                val marker = "/Android/data/"
                val idx = extDir.absolutePath.indexOf(marker)
                if (idx > 0) {
                    val volRoot = File(extDir.absolutePath.substring(0, idx))
                    if (volRoot.exists() && volRoot.canRead()) {
                        roots.add(volRoot)
                    }
                }
            }
        } catch (_: Throwable) {}

        // Check /storage directly for mounted volumes if readable.
        try {
            val storageDir = File("/storage")
            storageDir.listFiles()?.forEach { child ->
                if (child.isDirectory && child.canRead() &&
                    child.name != "self" && child.name != "emulated"
                ) {
                    roots.add(child)
                }
            }
        } catch (_: Throwable) {}

        return roots.toList()
    }

    private fun walkDirectory(
        dir: File,
        includeVideo: Boolean,
        includeAudio: Boolean,
        allowHidden: Boolean,
        depth: Int,
        maxDepth: Int,
        out: MutableList<Map<String, Any?>>,
    ) {
        if (depth > maxDepth) return
        val name = dir.name
        val lowerName = name.lowercase(Locale.ROOT)
        val path = dir.absolutePath

        // Skip protected Android/data & Android/obb sandboxes (never Android/media!).
        if (path.endsWith("/Android/data") || path.endsWith("/Android/obb")) return
        if (depth > 0 && skipDirNames.contains(lowerName)) return
        if (!allowHidden && depth > 0 && name.startsWith(".")) return

        val entries = try {
            dir.listFiles()
        } catch (_: Throwable) {
            return
        } ?: return

        val dirFolderName = friendlyFolderName(path, name.ifEmpty { "Storage" })

        for (entry in entries) {
            val entryName = entry.name
            if (entryName.startsWith(".trashed-")) continue
            val ext = extensionOf(entryName)
            val mediaType = if (ext.isNotEmpty()) {
                when {
                    includeVideo && videoExtensions.contains(ext) -> "video"
                    includeAudio && audioExtensions.contains(ext) -> "audio"
                    else -> null
                }
            } else null

            // Check matching media extension BEFORE calling isDirectory()/length() so non-media
            // files (e.g. thousands of JPEGs/PNGs) avoid extra stat() syscalls.
            if (mediaType != null && entry.isFile) {
                val size = entry.length()
                if (size <= 0L) continue
                val modMs = entry.lastModified()
                val absPath = entry.absolutePath
                out.add(
                    mapOf(
                        "externalId" to "file_${absPath.hashCode().toUInt()}_$size",
                        "uri" to absPath,
                        "contentUri" to null,
                        "mediaType" to mediaType,
                        "fileName" to entryName,
                        "title" to titleOf(entryName),
                        "format" to ext,
                        "mimeType" to "$mediaType/$ext",
                        "folderPath" to path,
                        "folderName" to dirFolderName,
                        "fileSize" to size,
                        "durationMs" to 0L,
                        "width" to 0,
                        "height" to 0,
                        "dateModifiedMs" to modMs,
                        "dateAddedMs" to modMs,
                    )
                )
            } else if (ext.isEmpty() || mediaType == null) {
                if (entry.isDirectory) {
                    walkDirectory(entry, includeVideo, includeAudio, allowHidden, depth + 1, maxDepth, out)
                }
            }
        }
    }

    private fun extensionOf(name: String): String {
        val dot = name.lastIndexOf('.')
        if (dot <= 0 || dot >= name.length - 1) return ""
        return name.substring(dot + 1).lowercase(Locale.ROOT)
    }

    private fun titleOf(name: String): String {
        val dot = name.lastIndexOf('.')
        return if (dot > 0) name.substring(0, dot) else name
    }

    private fun parentPathOf(path: String): String {
        val slash = path.lastIndexOf('/')
        return if (slash > 0) path.substring(0, slash) else path
    }

    private fun baseNameOf(path: String): String {
        val trimmed = path.trimEnd('/')
        val slash = trimmed.lastIndexOf('/')
        return if (slash >= 0 && slash < trimmed.length - 1) trimmed.substring(slash + 1) else trimmed
    }

    private fun friendlyFolderName(folderPath: String, fallback: String): String {
        val lower = folderPath.lowercase(Locale.ROOT)
        return when {
            lower.contains("whatsapp video") -> "WhatsApp Video"
            lower.contains("whatsapp audio") || lower.contains("whatsapp voice") -> "WhatsApp Audio"
            lower.contains("telegram video") -> "Telegram Video"
            lower.contains("telegram audio") -> "Telegram Audio"
            lower.endsWith("/dcim/camera") -> "Camera"
            lower.contains("screenrecord") || lower.contains("screen record") -> "Screen Recordings"
            fallback.isEmpty() || fallback == "0" -> "Internal Storage"
            else -> fallback
        }
    }

    private fun queryVideos(): List<Map<String, Any?>> {
        val result = ArrayList<Map<String, Any?>>(128)
        val collection: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        } else {
            MediaStore.Video.Media.EXTERNAL_CONTENT_URI
        }

        val projection = mutableListOf(
            MediaStore.Video.Media._ID,
            MediaStore.Video.Media.DISPLAY_NAME,
            MediaStore.Video.Media.DATA,
            MediaStore.Video.Media.SIZE,
            MediaStore.Video.Media.DURATION,
            MediaStore.Video.Media.WIDTH,
            MediaStore.Video.Media.HEIGHT,
            MediaStore.Video.Media.MIME_TYPE,
            MediaStore.Video.Media.DATE_MODIFIED,
            MediaStore.Video.Media.DATE_ADDED,
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            projection.add(MediaStore.Video.Media.RELATIVE_PATH)
        }

        val sortOrder = "${MediaStore.Video.Media.DATE_MODIFIED} DESC"
        context.contentResolver.query(collection, projection.toTypedArray(), null, null, sortOrder)?.use { cursor ->
            val idCol = cursor.getColumnIndex(MediaStore.Video.Media._ID)
            val nameCol = cursor.getColumnIndex(MediaStore.Video.Media.DISPLAY_NAME)
            val dataCol = cursor.getColumnIndex(MediaStore.Video.Media.DATA)
            val sizeCol = cursor.getColumnIndex(MediaStore.Video.Media.SIZE)
            val durCol = cursor.getColumnIndex(MediaStore.Video.Media.DURATION)
            val widthCol = cursor.getColumnIndex(MediaStore.Video.Media.WIDTH)
            val heightCol = cursor.getColumnIndex(MediaStore.Video.Media.HEIGHT)
            val mimeCol = cursor.getColumnIndex(MediaStore.Video.Media.MIME_TYPE)
            val modCol = cursor.getColumnIndex(MediaStore.Video.Media.DATE_MODIFIED)
            val addCol = cursor.getColumnIndex(MediaStore.Video.Media.DATE_ADDED)
            val relCol = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                cursor.getColumnIndex(MediaStore.Video.Media.RELATIVE_PATH)
            } else -1

            while (cursor.moveToNext()) {
                if (idCol < 0) continue
                val id = cursor.getLong(idCol)
                val filePath = if (dataCol >= 0) cursor.getString(dataCol) else null
                if (filePath != null && (filePath.contains("/.trashed-") || filePath.contains("/.thumbnails/"))) continue
                val contentUri = ContentUris.withAppendedId(collection, id).toString()
                val name = (if (nameCol >= 0) cursor.getString(nameCol) else null)
                    ?: filePath?.let { baseNameOf(it) }
                    ?: "video_$id.mp4"
                if (name.startsWith(".trashed-")) continue
                val relPath = if (relCol >= 0) cursor.getString(relCol) else null
                val folderPath = filePath?.takeIf { it.isNotEmpty() }?.let { parentPathOf(it) }
                    ?: relPath?.trimEnd('/')
                    ?: "Videos"
                val folderName = friendlyFolderName(folderPath, baseNameOf(folderPath).ifEmpty { "Videos" })
                val ext = extensionOf(name)
                val size = if (sizeCol >= 0) cursor.getLong(sizeCol) else 0L
                val cleanPath = filePath?.takeIf { it.isNotEmpty() }

                result.add(
                    mapOf(
                        "externalId" to "vid_$id",
                        "uri" to (cleanPath ?: contentUri),
                        "contentUri" to contentUri,
                        "mediaType" to "video",
                        "fileName" to name,
                        "title" to titleOf(name),
                        "format" to ext,
                        "mimeType" to ((if (mimeCol >= 0) cursor.getString(mimeCol) else null) ?: "video/*"),
                        "folderPath" to folderPath,
                        "folderName" to folderName,
                        "fileSize" to size,
                        "durationMs" to (if (durCol >= 0) cursor.getLong(durCol) else 0L),
                        "width" to (if (widthCol >= 0) cursor.getInt(widthCol) else 0),
                        "height" to (if (heightCol >= 0) cursor.getInt(heightCol) else 0),
                        "dateModifiedMs" to (if (modCol >= 0) cursor.getLong(modCol) * 1000L else 0L),
                        "dateAddedMs" to (if (addCol >= 0) cursor.getLong(addCol) * 1000L else 0L),
                    )
                )
            }
        }
        return result
    }

    private fun queryAudio(): List<Map<String, Any?>> {
        val result = ArrayList<Map<String, Any?>>(128)
        val collection: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        } else {
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }

        val projection = mutableListOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.DATA,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.MIME_TYPE,
            MediaStore.Audio.Media.DATE_MODIFIED,
            MediaStore.Audio.Media.DATE_ADDED,
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            projection.add(MediaStore.Audio.Media.RELATIVE_PATH)
        }

        val sortOrder = "${MediaStore.Audio.Media.DATE_MODIFIED} DESC"
        context.contentResolver.query(collection, projection.toTypedArray(), null, null, sortOrder)?.use { cursor ->
            val idCol = cursor.getColumnIndex(MediaStore.Audio.Media._ID)
            val nameCol = cursor.getColumnIndex(MediaStore.Audio.Media.DISPLAY_NAME)
            val titleCol = cursor.getColumnIndex(MediaStore.Audio.Media.TITLE)
            val artistCol = cursor.getColumnIndex(MediaStore.Audio.Media.ARTIST)
            val albumCol = cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM)
            val dataCol = cursor.getColumnIndex(MediaStore.Audio.Media.DATA)
            val sizeCol = cursor.getColumnIndex(MediaStore.Audio.Media.SIZE)
            val durCol = cursor.getColumnIndex(MediaStore.Audio.Media.DURATION)
            val mimeCol = cursor.getColumnIndex(MediaStore.Audio.Media.MIME_TYPE)
            val modCol = cursor.getColumnIndex(MediaStore.Audio.Media.DATE_MODIFIED)
            val addCol = cursor.getColumnIndex(MediaStore.Audio.Media.DATE_ADDED)
            val relCol = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                cursor.getColumnIndex(MediaStore.Audio.Media.RELATIVE_PATH)
            } else -1

            while (cursor.moveToNext()) {
                if (idCol < 0) continue
                val id = cursor.getLong(idCol)
                val filePath = if (dataCol >= 0) cursor.getString(dataCol) else null
                if (filePath != null && (filePath.contains("/.trashed-") || filePath.contains("/.thumbnails/"))) continue
                val contentUri = ContentUris.withAppendedId(collection, id).toString()
                val name = (if (nameCol >= 0) cursor.getString(nameCol) else null)
                    ?: filePath?.let { baseNameOf(it) }
                    ?: "audio_$id.mp3"
                if (name.startsWith(".trashed-")) continue
                val relPath = if (relCol >= 0) cursor.getString(relCol) else null
                val folderPath = filePath?.takeIf { it.isNotEmpty() }?.let { parentPathOf(it) }
                    ?: relPath?.trimEnd('/')
                    ?: "Music"
                val folderName = friendlyFolderName(folderPath, baseNameOf(folderPath).ifEmpty { "Music" })
                val ext = extensionOf(name)
                val cleanPath = filePath?.takeIf { it.isNotEmpty() }
                val rawArtist = if (artistCol >= 0) cursor.getString(artistCol) else null
                val artist = if (rawArtist.isNullOrBlank() || rawArtist == "<unknown>") "Unknown Artist" else rawArtist
                val rawAlbum = if (albumCol >= 0) cursor.getString(albumCol) else null
                val album = if (rawAlbum.isNullOrBlank() || rawAlbum == "<unknown>") "Unknown Album" else rawAlbum

                result.add(
                    mapOf(
                        "externalId" to "aud_$id",
                        "uri" to (cleanPath ?: contentUri),
                        "contentUri" to contentUri,
                        "mediaType" to "audio",
                        "fileName" to name,
                        "title" to ((if (titleCol >= 0) cursor.getString(titleCol) else null) ?: titleOf(name)),
                        "artist" to artist,
                        "album" to album,
                        "format" to ext,
                        "mimeType" to ((if (mimeCol >= 0) cursor.getString(mimeCol) else null) ?: "audio/*"),
                        "folderPath" to folderPath,
                        "folderName" to folderName,
                        "fileSize" to (if (sizeCol >= 0) cursor.getLong(sizeCol) else 0L),
                        "durationMs" to (if (durCol >= 0) cursor.getLong(durCol) else 0L),
                        "width" to 0,
                        "height" to 0,
                        "dateModifiedMs" to (if (modCol >= 0) cursor.getLong(modCol) * 1000L else 0L),
                        "dateAddedMs" to (if (addCol >= 0) cursor.getLong(addCol) * 1000L else 0L),
                    )
                )
            }
        }
        return result
    }

    /**
     * Filters MediaStore.Files directly in SQLite so we only cross Binder IPC for actual
     * video/audio rows (instead of pulling 50,000+ images, PDFs, and caches).
     */
    private fun queryFilesFallback(includeVideo: Boolean, includeAudio: Boolean): List<Map<String, Any?>> {
        val result = ArrayList<Map<String, Any?>>(64)
        val collection: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL)
        } else {
            MediaStore.Files.getContentUri("external")
        }
        val projection = arrayOf(
            MediaStore.Files.FileColumns._ID,
            MediaStore.Files.FileColumns.DISPLAY_NAME,
            MediaStore.Files.FileColumns.DATA,
            MediaStore.Files.FileColumns.SIZE,
            MediaStore.Files.FileColumns.MIME_TYPE,
            MediaStore.Files.FileColumns.DATE_MODIFIED,
            MediaStore.Files.FileColumns.DATE_ADDED,
        )

        val clauses = mutableListOf<String>()
        val args = mutableListOf<String>()
        if (includeVideo) {
            clauses.add("${MediaStore.Files.FileColumns.MEDIA_TYPE} = ${MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO}")
            clauses.add("${MediaStore.Files.FileColumns.MIME_TYPE} LIKE ?")
            args.add("video/%")
            for (ext in videoExtensions) {
                clauses.add("${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE ?")
                args.add("%.$ext")
            }
        }
        if (includeAudio) {
            clauses.add("${MediaStore.Files.FileColumns.MEDIA_TYPE} = ${MediaStore.Files.FileColumns.MEDIA_TYPE_AUDIO}")
            clauses.add("${MediaStore.Files.FileColumns.MIME_TYPE} LIKE ?")
            args.add("audio/%")
            for (ext in audioExtensions) {
                clauses.add("${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE ?")
                args.add("%.$ext")
            }
        }
        if (clauses.isEmpty()) return emptyList()

        val selection = "${MediaStore.Files.FileColumns.SIZE} > 0 AND (${clauses.joinToString(" OR ")})"
        val cursor = try {
            context.contentResolver.query(
                collection,
                projection,
                selection,
                args.toTypedArray(),
                "${MediaStore.Files.FileColumns.DATE_MODIFIED} DESC",
            )
        } catch (_: Throwable) {
            // Fallback for older OEM ROMs that reject complex DISPLAY_NAME LIKE selections.
            val simpleTypes = buildList {
                if (includeVideo) add(MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO.toString())
                if (includeAudio) add(MediaStore.Files.FileColumns.MEDIA_TYPE_AUDIO.toString())
            }
            context.contentResolver.query(
                collection,
                projection,
                "${MediaStore.Files.FileColumns.SIZE} > 0 AND ${MediaStore.Files.FileColumns.MEDIA_TYPE} IN (${simpleTypes.joinToString(",")})",
                null,
                "${MediaStore.Files.FileColumns.DATE_MODIFIED} DESC",
            )
        }

        cursor?.use { c ->
            val idCol = c.getColumnIndex(MediaStore.Files.FileColumns._ID)
            val nameCol = c.getColumnIndex(MediaStore.Files.FileColumns.DISPLAY_NAME)
            val dataCol = c.getColumnIndex(MediaStore.Files.FileColumns.DATA)
            val sizeCol = c.getColumnIndex(MediaStore.Files.FileColumns.SIZE)
            val mimeCol = c.getColumnIndex(MediaStore.Files.FileColumns.MIME_TYPE)
            val modCol = c.getColumnIndex(MediaStore.Files.FileColumns.DATE_MODIFIED)
            val addCol = c.getColumnIndex(MediaStore.Files.FileColumns.DATE_ADDED)

            while (c.moveToNext()) {
                if (idCol < 0) continue
                val id = c.getLong(idCol)
                val filePath = if (dataCol >= 0) c.getString(dataCol) else null
                if (filePath != null && (filePath.contains("/.trashed-") || filePath.contains("/.thumbnails/"))) continue
                val name = (if (nameCol >= 0) c.getString(nameCol) else null)
                    ?: filePath?.let { baseNameOf(it) }
                    ?: continue
                if (name.startsWith(".trashed-")) continue
                val ext = extensionOf(name)
                val mediaType = when {
                    includeVideo && videoExtensions.contains(ext) -> "video"
                    includeAudio && audioExtensions.contains(ext) -> "audio"
                    else -> continue
                }
                val contentUri = ContentUris.withAppendedId(collection, id).toString()
                val folderPath = filePath?.takeIf { it.isNotEmpty() }?.let { parentPathOf(it) } ?: "Storage"
                val folderName = friendlyFolderName(folderPath, baseNameOf(folderPath).ifEmpty { "Storage" })
                val cleanPath = filePath?.takeIf { it.isNotEmpty() }

                result.add(
                    mapOf(
                        "externalId" to "mf_$id",
                        "uri" to (cleanPath ?: contentUri),
                        "contentUri" to contentUri,
                        "mediaType" to mediaType,
                        "fileName" to name,
                        "title" to titleOf(name),
                        "format" to ext,
                        "mimeType" to ((if (mimeCol >= 0) c.getString(mimeCol) else null) ?: "$mediaType/$ext"),
                        "folderPath" to folderPath,
                        "folderName" to folderName,
                        "fileSize" to (if (sizeCol >= 0) c.getLong(sizeCol) else 0L),
                        "durationMs" to 0L,
                        "width" to 0,
                        "height" to 0,
                        "dateModifiedMs" to (if (modCol >= 0) c.getLong(modCol) * 1000L else 0L),
                        "dateAddedMs" to (if (addCol >= 0) c.getLong(addCol) * 1000L else 0L),
                    )
                )
            }
        }
        return result
    }
}
