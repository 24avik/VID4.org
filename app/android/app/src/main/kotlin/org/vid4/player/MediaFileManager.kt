package org.vid4.player

import android.app.Activity
import android.content.Context
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.util.UUID

/**
 * Handles REAL device-level file operations (never index-only fakes):
 * - moveToTrash(): moves real file bytes into Vid4.org's private trash folder
 *   and removes the original file + MediaStore entry (restorable via Undo / Recently Deleted).
 * - restoreFromTrash(): moves bytes back to the original path and triggers MediaScannerConnection
 *   so Android Gallery / Files / other players see it immediately again.
 * - deletePermanently(): removes actual bytes from device storage via File.delete(),
 *   contentResolver.delete(), or returns pending MediaStore.createDeleteRequest URIs
 *   so MainActivity can prompt the official Android system confirmation dialog on API 30+.
 */
class MediaFileManager(private val activity: Activity) {

    private val context: Context get() = activity.applicationContext

    private val trashDir: File by lazy {
        val base = context.getExternalFilesDir(null) ?: context.filesDir
        File(base, "vid4_trash").apply { mkdirs() }
    }

    fun moveToTrash(items: List<Map<String, Any?>>): Map<String, Any> {
        val trashed = mutableListOf<Map<String, Any?>>()
        val failed = mutableListOf<String>()
        val needsSystemDeleteUris = mutableListOf<String>()

        for (item in items) {
            val uriStr = (item["uri"] as? String ?: "").trim()
            val contentUriStr = (item["contentUri"] as? String)?.trim()
            val fileName = (item["fileName"] as? String ?: "media").replace(Regex("[^A-Za-z0-9._ -]"), "_")
            val idKey = item["externalId"] as? String ?: UUID.randomUUID().toString()

            if (uriStr.startsWith("http://") || uriStr.startsWith("https://")) {
                failed.add(idKey)
                continue
            }

            val destFile = File(trashDir, "${UUID.randomUUID().toString().take(8)}_$fileName")
            val moved = tryMoveFileToTrash(uriStr, contentUriStr, destFile)
            if (moved) {
                trashed.add(
                    mapOf(
                        "externalId" to idKey,
                        "trashPath" to destFile.absolutePath,
                    )
                )
            } else if (!contentUriStr.isNullOrEmpty() && contentUriStr.startsWith("content://")) {
                // If original removal was blocked by scoped storage, surface contentUri for system delete dialog.
                if (destFile.exists()) destFile.delete()
                needsSystemDeleteUris.add(contentUriStr)
            } else if (uriStr.startsWith("content://")) {
                if (destFile.exists()) destFile.delete()
                needsSystemDeleteUris.add(uriStr)
            } else {
                if (destFile.exists()) destFile.delete()
                failed.add(idKey)
            }
        }

        return mapOf(
            "trashed" to trashed,
            "failedIds" to failed,
            "needsSystemDeleteUris" to needsSystemDeleteUris,
        )
    }

    private fun tryMoveFileToTrash(uriStr: String, contentUriStr: String?, dest: File): Boolean {
        if (uriStr.startsWith("/")) {
            val src = File(uriStr)
            if (!src.exists()) return false
            // 1. Fast same-volume rename if writable
            if (src.renameTo(dest)) {
                notifyMediaRemoved(uriStr, contentUriStr)
                return true
            }
            // 2. Copy to trash then delete original (handles SD card -> internal trash)
            val copied = try {
                FileInputStream(src).use { input ->
                    FileOutputStream(dest).use { output ->
                        input.copyTo(output, bufferSize = 64 * 1024)
                    }
                }
                dest.exists() && dest.length() == src.length()
            } catch (_: Throwable) {
                false
            }
            if (!copied) return false
            val deleted = src.delete() || deleteViaContentResolver(contentUriStr)
            if (deleted) {
                notifyMediaRemoved(uriStr, contentUriStr)
                return true
            }
            // Original could not be removed from storage -> clean up copy so we don't duplicate bytes.
            dest.delete()
            return false
        }

        // Content URI fallback
        val contentUri = (uriStr.takeIf { it.startsWith("content://") } ?: contentUriStr) ?: return false
        val copied = try {
            context.contentResolver.openInputStream(Uri.parse(contentUri))?.use { input ->
                FileOutputStream(dest).use { output ->
                    input.copyTo(output, bufferSize = 64 * 1024)
                }
                true
            } ?: false
        } catch (_: Throwable) {
            false
        }
        if (!copied) return false
        val deleted = deleteViaContentResolver(contentUri)
        if (deleted) return true
        dest.delete()
        return false
    }

    private fun isInsideDir(file: File, dir: File): Boolean {
        val dirPath = try {
            dir.canonicalPath
        } catch (_: Throwable) {
            return false
        }
        val filePath = try {
            file.canonicalPath
        } catch (_: Throwable) {
            return false
        }
        return filePath.startsWith(dirPath + File.separator)
    }

    private fun isAppPrivatePath(file: File): Boolean {
        val fp = try {
            file.canonicalPath
        } catch (_: Throwable) {
            return true
        }
        val roots = listOfNotNull(
            context.filesDir,
            context.cacheDir,
            context.dataDir,
        )
        return roots.any { r ->
            val rp = try {
                r.canonicalPath
            } catch (_: Throwable) {
                return@any false
            }
            fp == rp || fp.startsWith(rp + File.separator)
        }
    }

    fun restoreFromTrash(trashPath: String, originalUri: String): Map<String, Any> {
        val src = File(trashPath)
        if (!isInsideDir(src, trashDir) || !src.exists()) {
            return mapOf("success" to false, "error" to "File no longer exists in Recently Deleted.")
        }

        val safeFallbackName = src.name.substringAfter("_")
            .replace(Regex("[/\\\\]|\\.\\."), "_")
            .ifBlank { "restored_media" }
        val targetPath = if (originalUri.startsWith("/")) {
            val candidate = File(originalUri)
            if (isAppPrivatePath(candidate)) {
                val fallbackDir = File(
                    android.os.Environment.getExternalStoragePublicDirectory(
                        android.os.Environment.DIRECTORY_DOWNLOADS
                    ),
                    "Vid4.org Restored"
                ).apply { mkdirs() }
                File(fallbackDir, safeFallbackName).absolutePath
            } else {
                candidate.canonicalPath
            }
        } else {
            val fallbackDir = File(
                android.os.Environment.getExternalStoragePublicDirectory(
                    android.os.Environment.DIRECTORY_DOWNLOADS
                ),
                "Vid4.org Restored"
            ).apply { mkdirs() }
            File(fallbackDir, safeFallbackName).absolutePath
        }

        val dest = File(targetPath)
        dest.parentFile?.mkdirs()

        val ok = try {
            if (src.renameTo(dest)) {
                true
            } else {
                FileInputStream(src).use { input ->
                    FileOutputStream(dest).use { output ->
                        input.copyTo(output, bufferSize = 64 * 1024)
                    }
                }
                if (dest.exists() && dest.length() == src.length()) {
                    src.delete()
                    true
                } else {
                    false
                }
            }
        } catch (e: Throwable) {
            return mapOf("success" to false, "error" to (e.message ?: "Restore failed"))
        }

        if (ok) {
            MediaScannerConnection.scanFile(context, arrayOf(dest.absolutePath), null, null)
            return mapOf("success" to true, "restoredPath" to dest.absolutePath)
        }
        return mapOf("success" to false, "error" to "Storage permission blocked restoring this file.")
    }

    fun deletePermanently(items: List<Map<String, Any?>>): Map<String, Any> {
        val deletedIds = mutableListOf<String>()
        val failedIds = mutableListOf<String>()
        val needsSystemDeleteUris = mutableListOf<String>()
        var bytesFreed = 0L

        for (item in items) {
            val key = item["key"] as? String ?: item["externalId"] as? String ?: ""
            val uriStr = (item["uri"] as? String ?: "").trim()
            val contentUriStr = (item["contentUri"] as? String)?.trim()
            val sizeHint = (item["fileSize"] as? Number)?.toLong() ?: 0L

            var deleted = false
            if (uriStr.startsWith("/")) {
                val f = File(uriStr)
                if (!f.exists()) {
                    // Already gone on disk
                    deleted = true
                } else {
                    val actualSize = f.length()
                    if (f.delete()) {
                        deleted = true
                        bytesFreed += actualSize
                        notifyMediaRemoved(uriStr, contentUriStr)
                    } else if (deleteViaContentResolver(contentUriStr)) {
                        deleted = true
                        bytesFreed += actualSize
                    }
                }
            } else if (uriStr.startsWith("content://")) {
                if (deleteViaContentResolver(uriStr)) {
                    deleted = true
                    bytesFreed += sizeHint
                }
            }

            if (deleted) {
                if (key.isNotEmpty()) deletedIds.add(key)
            } else {
                val candidate = contentUriStr?.takeIf { it.startsWith("content://") }
                    ?: uriStr.takeIf { it.startsWith("content://") }
                if (candidate != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    needsSystemDeleteUris.add(candidate)
                } else if (key.isNotEmpty()) {
                    failedIds.add(key)
                }
            }
        }

        return mapOf(
            "deletedIds" to deletedIds,
            "failedIds" to failedIds,
            "needsSystemDeleteUris" to needsSystemDeleteUris,
            "bytesFreed" to bytesFreed,
        )
    }

    fun deleteTrashFileOnly(trashPath: String): Boolean {
        val f = File(trashPath)
        if (!isInsideDir(f, trashDir)) return false
        return !f.exists() || f.delete()
    }

    private fun deleteViaContentResolver(contentUriStr: String?): Boolean {
        if (contentUriStr.isNullOrEmpty() || !contentUriStr.startsWith("content://")) return false
        return try {
            context.contentResolver.delete(Uri.parse(contentUriStr), null, null) > 0
        } catch (_: Throwable) {
            false
        }
    }

    private fun notifyMediaRemoved(path: String, contentUriStr: String?) {
        try {
            deleteViaContentResolver(contentUriStr)
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                context.contentResolver.delete(
                    MediaStore.Files.getContentUri("external"),
                    "${MediaStore.Files.FileColumns.DATA} = ?",
                    arrayOf(path),
                )
            }
            MediaScannerConnection.scanFile(context, arrayOf(path), null, null)
        } catch (_: Throwable) {}
    }
}
