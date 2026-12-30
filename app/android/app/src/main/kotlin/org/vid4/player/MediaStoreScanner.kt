package org.vid4.player

import android.content.ContentUris
import android.content.Context
import android.content.pm.PackageManager
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.ContextCompat
import androidx.documentfile.provider.DocumentFile
import java.io.File

/**
 * Discovers ALL accessible videos and audio across the entire Android device:
 * 1. MediaStore.Video.Media & MediaStore.Audio.Media (all volumes including SD cards)
 * 2. MediaStore.Files extension fallback (catches MKV, AVI, FLV, TS, M4V, WMV, Opus, FLAC
 *    that some OEM MediaStore indexers miss or tag as MEDIA_TYPE_NONE)
 * 3. Direct walk of readable shared storage roots (internal storage + SD cards +
 *    DCIM, Movies, Download, Music, Recordings, WhatsApp/Telegram media in Android/media)
 *    skipping inaccessible app-private sandboxes (Android/data, Android/obb).
 * 4. Storage Access Framework (SAF) tree URIs picked by the user.
 */
class MediaStoreScanner(private val context: Context) {

    private val videoExtensions = setOf(
        "mp4", "mkv", "avi", "mov", "webm", "flv", "ts", "m4v", "3gp", "wmv", "mpeg", "mpg", "m2ts",
    )
    private val audioExtensions = setOf(
        "mp3", "aac", "m4a", "flac", "wav", "ogg", "opus", "wma", "alac", "aiff", "amr", "ape",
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
        // Deduplicate by normalized lowercase absolute path OR contentUri so MediaStore + File walk never double-count.
        val itemsByKey = LinkedHashMap<String, Map<String, Any?>>()
        val inaccessible = mutableListOf<Map<String, String>>()
        val allFiles = hasAllFilesAccess()
        val hasVideo = allFiles || hasFullVideoPermission() || isPartialVisualAccessGranted()
        val hasAudio = allFiles || hasFullAudioPermission()
        val partialAccess = !allFiles && isPartialVisualAccessGranted()

        if (hasVideo) {
            safeQuery("MediaStore Videos", inaccessible) {
                for (entry in queryVideos()) {
                    itemsByKey[dedupeKey(entry)] = entry
                }
            }
        } else {
            inaccessible.add(
                mapOf(
                    "location" to "Device Videos",
                    "reason" to "Allow Video access to show videos from your device.",
                )
            )
        }

        if (hasAudio) {
            safeQuery("MediaStore Audio", inaccessible) {
                for (entry in queryAudio()) {
                    itemsByKey[dedupeKey(entry)] = entry
                }
            }
        } else {
            inaccessible.add(
                mapOf(
                    "location" to "Device Music & Audio",
                    "reason" to "Allow Audio access to show music and recordings.",
                )
            )
        }

        // Fallback query on MediaStore.Files catches .mkv/.avi/.flv/.ts/.wmv/.opus not classified by OEM indexers.
        if (hasVideo || hasAudio) {
            safeQuery("Extended Media Index", inaccessible) {
                for (entry in queryFilesFallback(includeVideo = hasVideo, includeAudio = hasAudio)) {
                    val key = dedupeKey(entry)
                    if (!itemsByKey.containsKey(key)) {
                        itemsByKey[key] = entry
                    }
                }
            }
        }

        // Direct storage crawl discovers folders skipped by MediaStore (Telegram, WhatsApp in Android/media,
        // USB/SD roots, custom folders, .nomedia bypass only for user-enabled All Files Access).
        if (allFiles || hasVideo || hasAudio) {
            safeQuery("Device Storage Folders", inaccessible) {
                for (root in storageRoots()) {
                    walkDirectory(
                        dir = root,
                        includeVideo = hasVideo,
                        includeAudio = hasAudio,
                        allowHidden = allFiles,
                        depth = 0,
                        maxDepth = 8,
                        out = itemsByKey,
                    )
                }
            }
        }

        if (!allFiles && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            inaccessible.add(
                mapOf(
                    "location" to "Other hidden folders & unindexed files",
                    "reason" to "Optional: enable All Files Access in Settings or use Add Folder to scan extra locations.",
                )
            )
        }

        val items = itemsByKey.values.toList()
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
        val root = DocumentFile.fromTreeUri(context, treeUri) ?: return emptyList()
        val found = mutableListOf<Map<String, Any?>>()
        walkDocumentFile(root, root.name ?: "Selected Folder", 0, 6, found)
        return found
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
                if (name.startsWith(".")) continue
                walkDocumentFile(child, name, depth + 1, maxDepth, out)
            } else if (child.isFile) {
                val ext = name.substringAfterLast('.', "").lowercase()
                val mediaType = when {
                    videoExtensions.contains(ext) -> "video"
                    audioExtensions.contains(ext) -> "audio"
                    else -> continue
                }
                val uriStr = child.uri.toString()
                val modMs = child.lastModified()
                out.add(
                    mapOf(
                        "externalId" to "saf_${uriStr.hashCode().toUInt()}_${child.length()}",
                        "uri" to uriStr,
                        "contentUri" to uriStr,
                        "mediaType" to mediaType,
                        "fileName" to name,
                        "title" to name.substringBeforeLast('.'),
                        "format" to ext,
                        "mimeType" to (child.type ?: "$mediaType/$ext"),
                        "folderPath" to (dir.uri.toString()),
                        "folderName" to folderLabel,
                        "fileSize" to child.length(),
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

    private fun safeQuery(
        label: String,
        inaccessible: MutableList<Map<String, String>>,
        block: () -> Unit,
    ) {
        try {
            block()
        } catch (e: SecurityException) {
            inaccessible.add(
                mapOf(
                    "location" to label,
                    "reason" to "Permission required to read $label.",
                )
            )
        } catch (e: Throwable) {
            inaccessible.add(
                mapOf(
                    "location" to label,
                    "reason" to (e.message ?: "Unable to query $label"),
                )
            )
        }
    }

    private fun dedupeKey(item: Map<String, Any?>): String {
        val uri = (item["uri"] as? String ?: "").trim()
        if (uri.startsWith("/")) return uri.lowercase()
        val contentUri = (item["contentUri"] as? String ?: "").trim()
        if (contentUri.isNotEmpty()) return contentUri.lowercase()
        return "${item["fileName"]}:${item["fileSize"]}".lowercase()
    }

    private fun storageRoots(): List<File> {
        val roots = LinkedHashSet<File>()
        try {
            val primary = Environment.getExternalStorageDirectory()
            if (primary != null && primary.exists() && primary.canRead()) {
                roots.add(primary)
            }
        } catch (_: Throwable) {}

        // Also detect removable SD cards / secondary volumes via externalFilesDirs ancestor.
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
        out: MutableMap<String, Map<String, Any?>>,
    ) {
        if (depth > maxDepth) return
        val name = dir.name
        val path = dir.absolutePath

        // Skip protected Android/data and Android/obb sandboxes (never Android/media!).
        if (path.endsWith("/Android/data") || path.endsWith("/Android/obb")) return
        if (!allowHidden && depth > 0 && name.startsWith(".")) return
        if (depth > 0 && name.equals("cache", ignoreCase = true) && path.contains("/Android/")) return

        val entries = try {
            dir.listFiles()
        } catch (_: Throwable) {
            return
        } ?: return

        for (entry in entries) {
            if (entry.isDirectory) {
                walkDirectory(entry, includeVideo, includeAudio, allowHidden, depth + 1, maxDepth, out)
            } else if (entry.isFile && entry.length() > 0L) {
                val ext = entry.extension.lowercase()
                val mediaType = when {
                    includeVideo && videoExtensions.contains(ext) -> "video"
                    includeAudio && audioExtensions.contains(ext) -> "audio"
                    else -> continue
                }
                val key = entry.absolutePath.lowercase()
                if (out.containsKey(key)) continue

                val parent = entry.parentFile
                val folderPath = parent?.absolutePath ?: "Storage"
                val folderName = friendlyFolderName(folderPath, parent?.name ?: "Storage")
                var width = 0
                var height = 0
                var durationMs = 0L

                // Lightweight metadata read only for newly discovered unindexed files (capped at reasonable time).
                if (out.size < 400) {
                    val meta = quickMetadata(entry.absolutePath, mediaType)
                    durationMs = meta.first
                    width = meta.second
                    height = meta.third
                }

                val modMs = entry.lastModified()
                out[key] = mapOf(
                    "externalId" to "file_${entry.absolutePath.hashCode().toUInt()}_${entry.length()}",
                    "uri" to entry.absolutePath,
                    "contentUri" to null,
                    "mediaType" to mediaType,
                    "fileName" to entry.name,
                    "title" to entry.nameWithoutExtension,
                    "format" to ext,
                    "mimeType" to "$mediaType/$ext",
                    "folderPath" to folderPath,
                    "folderName" to folderName,
                    "fileSize" to entry.length(),
                    "durationMs" to durationMs,
                    "width" to width,
                    "height" to height,
                    "dateModifiedMs" to modMs,
                    "dateAddedMs" to modMs,
                )
            }
        }
    }

    private fun quickMetadata(path: String, mediaType: String): Triple<Long, Int, Int> {
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(path)
            val dur = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L
            val w = if (mediaType == "video") {
                retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull() ?: 0
            } else 0
            val h = if (mediaType == "video") {
                retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toIntOrNull() ?: 0
            } else 0
            Triple(dur, w, h)
        } catch (_: Throwable) {
            Triple(0L, 0, 0)
        } finally {
            try {
                retriever.release()
            } catch (_: Throwable) {}
        }
    }

    private fun friendlyFolderName(folderPath: String, fallback: String): String {
        val lower = folderPath.lowercase()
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
        val result = mutableListOf<Map<String, Any?>>()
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
                val contentUri = ContentUris.withAppendedId(collection, id).toString()
                val filePath = if (dataCol >= 0) cursor.getString(dataCol) else null
                val name = (if (nameCol >= 0) cursor.getString(nameCol) else null)
                    ?: filePath?.substringAfterLast('/')
                    ?: "video_$id.mp4"
                val relPath = if (relCol >= 0) cursor.getString(relCol) else null
                val folderPath = filePath?.let { File(it).parent }
                    ?: relPath?.trimEnd('/')
                    ?: "Videos"
                val folderName = friendlyFolderName(folderPath, File(folderPath).name.ifEmpty { "Videos" })
                val ext = name.substringAfterLast('.', "").lowercase()
                val size = if (sizeCol >= 0) cursor.getLong(sizeCol) else 0L
                val readablePath = filePath?.takeIf { it.isNotEmpty() && File(it).exists() }

                result.add(
                    mapOf(
                        "externalId" to "vid_$id",
                        "uri" to (readablePath ?: contentUri),
                        "contentUri" to contentUri,
                        "mediaType" to "video",
                        "fileName" to name,
                        "title" to name.substringBeforeLast('.'),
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
        val result = mutableListOf<Map<String, Any?>>()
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
                val contentUri = ContentUris.withAppendedId(collection, id).toString()
                val filePath = if (dataCol >= 0) cursor.getString(dataCol) else null
                val name = (if (nameCol >= 0) cursor.getString(nameCol) else null)
                    ?: filePath?.substringAfterLast('/')
                    ?: "audio_$id.mp3"
                val relPath = if (relCol >= 0) cursor.getString(relCol) else null
                val folderPath = filePath?.let { File(it).parent }
                    ?: relPath?.trimEnd('/')
                    ?: "Music"
                val folderName = friendlyFolderName(folderPath, File(folderPath).name.ifEmpty { "Music" })
                val ext = name.substringAfterLast('.', "").lowercase()
                val readablePath = filePath?.takeIf { it.isNotEmpty() && File(it).exists() }
                val rawArtist = if (artistCol >= 0) cursor.getString(artistCol) else null
                val artist = if (rawArtist.isNullOrBlank() || rawArtist == "<unknown>") "Unknown Artist" else rawArtist
                val rawAlbum = if (albumCol >= 0) cursor.getString(albumCol) else null
                val album = if (rawAlbum.isNullOrBlank() || rawAlbum == "<unknown>") "Unknown Album" else rawAlbum

                result.add(
                    mapOf(
                        "externalId" to "aud_$id",
                        "uri" to (readablePath ?: contentUri),
                        "contentUri" to contentUri,
                        "mediaType" to "audio",
                        "fileName" to name,
                        "title" to ((if (titleCol >= 0) cursor.getString(titleCol) else null) ?: name.substringBeforeLast('.')),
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

    private fun queryFilesFallback(includeVideo: Boolean, includeAudio: Boolean): List<Map<String, Any?>> {
        val result = mutableListOf<Map<String, Any?>>()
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
        context.contentResolver.query(
            collection,
            projection,
            "${MediaStore.Files.FileColumns.SIZE} > 0",
            null,
            "${MediaStore.Files.FileColumns.DATE_MODIFIED} DESC",
        )?.use { cursor ->
            val idCol = cursor.getColumnIndex(MediaStore.Files.FileColumns._ID)
            val nameCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.DISPLAY_NAME)
            val dataCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.DATA)
            val sizeCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.SIZE)
            val mimeCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.MIME_TYPE)
            val modCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.DATE_MODIFIED)
            val addCol = cursor.getColumnIndex(MediaStore.Files.FileColumns.DATE_ADDED)

            while (cursor.moveToNext()) {
                if (idCol < 0) continue
                val id = cursor.getLong(idCol)
                val filePath = if (dataCol >= 0) cursor.getString(dataCol) else null
                val name = (if (nameCol >= 0) cursor.getString(nameCol) else null)
                    ?: filePath?.substringAfterLast('/')
                    ?: continue
                val ext = name.substringAfterLast('.', "").lowercase()
                val mediaType = when {
                    includeVideo && videoExtensions.contains(ext) -> "video"
                    includeAudio && audioExtensions.contains(ext) -> "audio"
                    else -> continue
                }
                val contentUri = ContentUris.withAppendedId(collection, id).toString()
                val folderPath = filePath?.let { File(it).parent } ?: "Storage"
                val folderName = friendlyFolderName(folderPath, File(folderPath).name.ifEmpty { "Storage" })
                val readablePath = filePath?.takeIf { it.isNotEmpty() && File(it).exists() }

                result.add(
                    mapOf(
                        "externalId" to "mf_$id",
                        "uri" to (readablePath ?: contentUri),
                        "contentUri" to contentUri,
                        "mediaType" to mediaType,
                        "fileName" to name,
                        "title" to name.substringBeforeLast('.'),
                        "format" to ext,
                        "mimeType" to ((if (mimeCol >= 0) cursor.getString(mimeCol) else null) ?: "$mediaType/$ext"),
                        "folderPath" to folderPath,
                        "folderName" to folderName,
                        "fileSize" to (if (sizeCol >= 0) cursor.getLong(sizeCol) else 0L),
                        "durationMs" to 0L,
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
}
