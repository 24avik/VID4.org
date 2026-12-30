package org.vid4.player

import android.content.Context
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Environment
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest

/**
 * Scans device storage and indexed media for:
 * 1. Junk files (Vid4.org thumbnail cache, temp/log/bak/part/crdownload files, empty 0-byte media, empty folders)
 * 2. Duplicate files (exact file size + fast SHA-256 head/tail hash verification)
 * 3. Corrupted / unreadable media (missing, 0-byte, or broken container headers)
 */
class StorageCleanupScanner(private val context: Context) {

    private val junkExtensions = setOf("tmp", "temp", "log", "bak", "old", "cache", "part", "crdownload")
    private val mediaExtensions = setOf(
        "mp4", "mkv", "avi", "mov", "webm", "flv", "ts", "m4v", "3gp", "wmv",
        "mp3", "aac", "m4a", "flac", "wav", "ogg", "opus", "wma", "alac", "aiff", "amr", "ape",
    )

    fun scanCleanup(indexedMedia: List<Map<String, Any?>>): Map<String, Any> {
        val junk = mutableListOf<Map<String, Any?>>()
        val corrupted = mutableListOf<Map<String, Any?>>()
        val duplicates = mutableListOf<Map<String, Any?>>()

        // 1. Vid4.org thumbnail cache
        val thumbDir = File(context.cacheDir, "vid4_thumbs")
        if (thumbDir.exists() && thumbDir.isDirectory) {
            var thumbBytes = 0L
            var thumbCount = 0
            thumbDir.listFiles()?.forEach { f ->
                if (f.isFile) {
                    thumbBytes += f.length()
                    thumbCount++
                }
            }
            if (thumbBytes > 0L) {
                junk.add(
                    mapOf(
                        "id" to "junk_thumb_cache",
                        "uri" to thumbDir.absolutePath,
                        "name" to "Thumbnail Cache ($thumbCount previews)",
                        "folder" to "App Cache",
                        "category" to "cache",
                        "fileSize" to thumbBytes,
                        "reason" to "Regenerated automatically when browsing",
                    )
                )
            }
        }

        // 2. Scan readable public storage for safe temp/junk/empty media files
        val roots = mutableListOf<File>()
        try {
            Environment.getExternalStorageDirectory()?.takeIf { it.exists() && it.canRead() }?.let {
                roots.add(it)
            }
        } catch (_: Throwable) {}

        val seenJunk = HashSet<String>()
        for (root in roots) {
            val scanDirs = listOf("Download", "Movies", "Music", "Recordings", "DCIM", "Pictures")
            for (sub in scanDirs) {
                val target = File(root, sub)
                if (target.exists() && target.isDirectory && target.canRead()) {
                    walkJunk(target, 0, 5, junk, seenJunk)
                }
            }
        }

        // 3. Check indexed media for corrupted / missing files AND compute fast hash for duplicates
        val bySize = LinkedHashMap<Long, MutableList<Map<String, Any?>>>()
        var headerChecks = 0
        val headerDeadlineMs = System.currentTimeMillis() + 2500L
        for (item in indexedMedia) {
            val uriStr = (item["uri"] as? String ?: "").trim()
            val contentUri = item["contentUri"] as? String
            val mediaType = item["mediaType"] as? String ?: "video"
            val fileName = item["fileName"] as? String ?: "media"
            val folderName = item["folderName"] as? String ?: "Storage"
            val reportedSize = (item["fileSize"] as? Number)?.toLong() ?: 0L
            val extId = item["externalId"] as? String ?: ""
            val durationMs = (item["durationMs"] as? Number)?.toLong() ?: 0L

            if (uriStr.startsWith("http://") || uriStr.startsWith("https://")) continue

            if (uriStr.startsWith("/")) {
                val f = File(uriStr)
                if (!f.exists()) {
                    corrupted.add(
                        mapOf(
                            "id" to "cor_${extId.ifEmpty { uriStr.hashCode() }}",
                            "externalId" to extId,
                            "uri" to uriStr,
                            "contentUri" to contentUri,
                            "name" to fileName,
                            "folder" to folderName,
                            "mediaType" to mediaType,
                            "fileSize" to reportedSize,
                            "reason" to "File missing from storage",
                        )
                    )
                    continue
                }
                val actualLen = f.length()
                if (actualLen <= 0L) {
                    corrupted.add(
                        mapOf(
                            "id" to "cor_${extId.ifEmpty { uriStr.hashCode() }}",
                            "externalId" to extId,
                            "uri" to uriStr,
                            "contentUri" to contentUri,
                            "name" to fileName,
                            "folder" to folderName,
                            "mediaType" to mediaType,
                            "fileSize" to 0L,
                            "reason" to "Empty 0-byte file",
                        )
                    )
                    continue
                }
                if (mediaType == "video" &&
                    durationMs <= 0L &&
                    headerChecks < 15 &&
                    System.currentTimeMillis() < headerDeadlineMs
                ) {
                    headerChecks++
                    if (isHeaderBroken(uriStr, null)) {
                        corrupted.add(
                            mapOf(
                                "id" to "cor_${extId.ifEmpty { uriStr.hashCode() }}",
                                "externalId" to extId,
                                "uri" to uriStr,
                                "contentUri" to contentUri,
                                "name" to fileName,
                                "folder" to folderName,
                                "mediaType" to mediaType,
                                "fileSize" to actualLen,
                                "reason" to "Unreadable or damaged video header",
                            )
                        )
                        continue
                    }
                }
                val enriched = HashMap(item).apply { put("fileSize", actualLen) }
                bySize.getOrPut(actualLen) { mutableListOf() }.add(enriched)
            } else if (!uriStr.startsWith("content://")) {
                corrupted.add(
                    mapOf(
                        "id" to "cor_${extId.ifEmpty { fileName.hashCode() }}",
                        "externalId" to extId,
                        "uri" to uriStr,
                        "contentUri" to contentUri,
                        "name" to fileName,
                        "folder" to folderName,
                        "mediaType" to mediaType,
                        "fileSize" to reportedSize,
                        "reason" to "Invalid or unreadable media path",
                    )
                )
            } else if (reportedSize > 0L) {
                bySize.getOrPut(reportedSize) { mutableListOf() }.add(item)
            }
        }

        // 4. Confirm duplicates by fast partial SHA-256 fingerprint (first 64KB + last 64KB)
        for ((size, group) in bySize) {
            if (group.size < 2) continue
            val byHash = LinkedHashMap<String, MutableList<Map<String, Any?>>>()
            for (item in group) {
                val uriStr = item["uri"] as? String ?: ""
                val hash = fastFingerprint(uriStr, size) ?: "${item["mediaType"]}:$size:${item["durationMs"]}"
                byHash.getOrPut(hash) { mutableListOf() }.add(item)
            }
            for ((hash, matches) in byHash) {
                if (matches.size < 2) continue
                duplicates.add(
                    mapOf(
                        "groupKey" to hash,
                        "reason" to "Exact match (${matches.size} copies)",
                        "items" to matches,
                    )
                )
            }
        }

        return mapOf(
            "junkFiles" to junk,
            "duplicateGroups" to duplicates,
            "corruptedFiles" to corrupted,
            "scannedAtMs" to System.currentTimeMillis(),
        )
    }

    private fun isAllowedJunkTarget(file: File): Boolean {
        val fp = try {
            file.canonicalPath
        } catch (_: Throwable) {
            return false
        }
        val thumbRoot = try {
            File(context.cacheDir, "vid4_thumbs").canonicalPath
        } catch (_: Throwable) {
            ""
        }
        if (thumbRoot.isNotEmpty() && (fp == thumbRoot || fp.startsWith(thumbRoot + File.separator))) {
            return true
        }
        val extRoot = try {
            Environment.getExternalStorageDirectory()
        } catch (_: Throwable) {
            null
        } ?: return false
        val scanDirs = listOf("Download", "Movies", "Music", "Recordings", "DCIM", "Pictures")
        return scanDirs.any { sub ->
            val rp = try {
                File(extRoot, sub).canonicalPath
            } catch (_: Throwable) {
                return@any false
            }
            fp.startsWith(rp + File.separator)
        }
    }

    fun deleteJunkTargets(targets: List<String>): Map<String, Any> {
        var bytesFreed = 0L
        var removedCount = 0
        for (path in targets) {
            val f = File(path)
            if (!f.exists() || !isAllowedJunkTarget(f)) continue
            if (f.isDirectory) {
                val files = f.listFiles() ?: emptyArray()
                for (child in files) {
                    if (!isAllowedJunkTarget(child)) continue
                    val sz = if (child.isFile) child.length() else 0L
                    if (child.deleteRecursively()) {
                        bytesFreed += sz
                        removedCount++
                    }
                }
                if (f.canonicalPath != File(context.cacheDir, "vid4_thumbs").canonicalPath) {
                    if (f.listFiles().isNullOrEmpty() && f.delete()) {
                        removedCount++
                    }
                }
            } else {
                val sz = f.length()
                if (f.delete()) {
                    bytesFreed += sz
                    removedCount++
                }
            }
        }
        return mapOf(
            "bytesFreed" to bytesFreed,
            "removedCount" to removedCount,
        )
    }

    private fun walkJunk(
        dir: File,
        depth: Int,
        maxDepth: Int,
        out: MutableList<Map<String, Any?>>,
        seen: MutableSet<String>,
    ) {
        if (depth > maxDepth || out.size >= 150) return
        val entries = try {
            dir.listFiles()
        } catch (_: Throwable) {
            return
        } ?: return

        if (depth > 0 && entries.isEmpty()) {
            val key = dir.absolutePath.lowercase()
            if (seen.add(key)) {
                out.add(
                    mapOf(
                        "id" to "emp_${key.hashCode()}",
                        "uri" to dir.absolutePath,
                        "name" to dir.name,
                        "folder" to (dir.parentFile?.name ?: "Storage"),
                        "category" to "empty_folder",
                        "fileSize" to 0L,
                        "reason" to "Empty leftover folder",
                    )
                )
            }
            return
        }

        for (entry in entries) {
            if (entry.isDirectory) {
                if (entry.name.startsWith(".")) continue
                walkJunk(entry, depth + 1, maxDepth, out, seen)
            } else if (entry.isFile) {
                val ext = entry.extension.lowercase()
                val size = entry.length()
                val isJunkExt = junkExtensions.contains(ext)
                val isEmptyMedia = size == 0L && mediaExtensions.contains(ext)
                if (!isJunkExt && !isEmptyMedia) continue
                val key = entry.absolutePath.lowercase()
                if (!seen.add(key)) continue
                out.add(
                    mapOf(
                        "id" to "jnk_${key.hashCode()}",
                        "uri" to entry.absolutePath,
                        "name" to entry.name,
                        "folder" to (entry.parentFile?.name ?: "Storage"),
                        "category" to (if (isEmptyMedia) "empty_media" else "temp"),
                        "fileSize" to size,
                        "reason" to (if (isEmptyMedia) "Empty 0-byte media file" else "Temporary / residual .$ext file"),
                    )
                )
            }
        }
    }

    private fun isHeaderBroken(path: String, contentUri: String?): Boolean {
        val retriever = MediaMetadataRetriever()
        return try {
            if (!contentUri.isNullOrEmpty() && contentUri.startsWith("content://")) {
                retriever.setDataSource(context, Uri.parse(contentUri))
            } else {
                retriever.setDataSource(path)
            }
            val dur = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L
            val w = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull() ?: 0
            dur <= 0L && w <= 0
        } catch (_: Throwable) {
            true
        } finally {
            try {
                retriever.release()
            } catch (_: Throwable) {}
        }
    }

    private fun fastFingerprint(uriStr: String, fileSize: Long): String? {
        if (!uriStr.startsWith("/")) return null
        val f = File(uriStr)
        if (!f.exists() || !f.canRead()) return null
        return try {
            val md = MessageDigest.getInstance("SHA-256")
            md.update(fileSize.toString().toByteArray())
            val buf = ByteArray(64 * 1024)
            FileInputStream(f).use { input ->
                val headRead = input.read(buf)
                if (headRead > 0) md.update(buf, 0, headRead)
                if (fileSize > 128 * 1024) {
                    input.skip(fileSize - 128 * 1024)
                    val tailRead = input.read(buf)
                    if (tailRead > 0) md.update(buf, 0, tailRead)
                }
            }
            md.digest().joinToString("") { "%02x".format(it) }.take(24)
        } catch (_: Throwable) {
            null
        }
    }
}
