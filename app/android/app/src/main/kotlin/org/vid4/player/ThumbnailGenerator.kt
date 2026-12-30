package org.vid4.player

import android.content.ContentUris
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.media.MediaMetadataRetriever
import android.media.ThumbnailUtils
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.util.Size
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest
import kotlin.math.max
import kotlin.math.min

/**
 * Generates and atomically caches video preview frames and audio album artwork.
 *
 * Video pipeline:
 *  1) ContentResolver.loadThumbnail (API 29+, 512x512 preserving aspect ratio)
 *  2) ThumbnailUtils.createVideoThumbnail on readable local file path (API 29+)
 *  3) MediaMetadataRetriever scaled frame extraction on content:// then file path,
 *     sampling multiple timestamps and skipping near-black fade-in frames.
 *
 * Audio pipeline:
 *  1) ContentResolver.loadThumbnail (API 29+, 512x512)
 *  2) MediaMetadataRetriever embeddedPicture on content:// then file path (inSampleSize scaled)
 *  3) MediaStore.Audio.Media.ALBUM_ID albumart URI fallback (inSampleSize scaled)
 */
class ThumbnailGenerator(private val context: Context) {

    private val cacheDir: File by lazy {
        File(context.cacheDir, "vid4_thumbs").apply { mkdirs() }
    }

    private val maxEdgePx = 512
    private val minValidBytes = 128L

    fun generateThumbnail(
        uriString: String,
        mediaType: String,
        fallbackPath: String? = null,
        durationMs: Long = 0L,
        force: Boolean = false,
    ): String? {
        val primary = uriString.trim()
        val rawFallback = fallbackPath?.trim()?.takeIf { it.isNotEmpty() }
        if (primary.isEmpty() && rawFallback == null) return null

        val cacheKey = sha256("$mediaType|${primary.ifEmpty { rawFallback!! }}")
        cacheDir.mkdirs()
        val outFile = File(cacheDir, "$cacheKey.jpg")
        if (!force && outFile.exists() && outFile.length() > minValidBytes) {
            return outFile.absolutePath
        }

        val candidates = buildList {
            if (primary.isNotEmpty()) add(primary)
            if (rawFallback != null && rawFallback != primary) add(rawFallback)
        }
        val contentUri = candidates.firstOrNull { it.startsWith("content://") }
        val localFilePath = candidates
            .map { if (it.startsWith("file://")) Uri.parse(it).path ?: "" else it }
            .firstOrNull { it.startsWith("/") && File(it).let { f -> f.exists() && f.isFile && f.canRead() } }

        val bitmap = if (mediaType == "audio") {
            extractAudioArt(contentUri, localFilePath)
        } else {
            extractVideoFrame(contentUri, localFilePath, durationMs)
        } ?: return null

        val sized = downscaleIfNeeded(bitmap)
        val tmpFile = File(cacheDir, "$cacheKey.${Thread.currentThread().id}.${System.nanoTime()}.tmp")
        return try {
            FileOutputStream(tmpFile).use { stream ->
                if (!sized.compress(Bitmap.CompressFormat.JPEG, 84, stream)) {
                    throw IllegalStateException("JPEG compress returned false")
                }
                stream.fd.sync()
            }
            if (tmpFile.length() <= minValidBytes) {
                tmpFile.delete()
                return null
            }
            if (outFile.exists() && force) {
                outFile.delete()
            }
            if (!tmpFile.renameTo(outFile)) {
                tmpFile.copyTo(outFile, overwrite = true)
                tmpFile.delete()
            }
            if (outFile.exists() && outFile.length() > minValidBytes) outFile.absolutePath else null
        } catch (_: Throwable) {
            try { tmpFile.delete() } catch (_: Throwable) {}
            null
        } finally {
            if (sized !== bitmap) {
                try { sized.recycle() } catch (_: Throwable) {}
            }
            try { bitmap.recycle() } catch (_: Throwable) {}
        }
    }

    private fun extractVideoFrame(
        contentUri: String?,
        localFilePath: String?,
        durationMs: Long,
    ): Bitmap? {
        var blackFallback: Bitmap? = null

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && contentUri != null) {
            val loaded = try {
                context.contentResolver.loadThumbnail(Uri.parse(contentUri), Size(maxEdgePx, maxEdgePx), null)
            } catch (_: Throwable) {
                null
            }
            if (loaded != null) {
                if (!isMostlyBlack(loaded)) return loaded
                blackFallback = loaded
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && localFilePath != null) {
            val loaded = try {
                ThumbnailUtils.createVideoThumbnail(File(localFilePath), Size(maxEdgePx, maxEdgePx), null)
            } catch (_: Throwable) {
                null
            }
            if (loaded != null) {
                if (!isMostlyBlack(loaded)) {
                    blackFallback?.recycle()
                    return loaded
                }
                if (blackFallback == null) blackFallback = loaded else loaded.recycle()
            }
        }

        val sources = buildList {
            if (contentUri != null) add(contentUri)
            if (localFilePath != null) add(localFilePath)
        }
        val timestampsUs = buildVideoTimestampsUs(durationMs)

        for (src in sources) {
            val extracted = extractVideoWithRetriever(src, timestampsUs)
            if (extracted != null) {
                if (!isMostlyBlack(extracted)) {
                    blackFallback?.recycle()
                    return extracted
                }
                if (blackFallback == null) blackFallback = extracted else extracted.recycle()
            }
        }

        return blackFallback
    }

    private fun buildVideoTimestampsUs(durationMs: Long): LongArray {
        if (durationMs <= 1500L) {
            return longArrayOf(300_000L, 0L)
        }
        val tenPctMs = min(max(durationMs / 10L, 1000L), 5000L)
        val midMs = durationMs / 2L
        return linkedSetOf(
            tenPctMs * 1000L,
            1_000_000L,
            min(3_000L, durationMs - 200L) * 1000L,
            midMs * 1000L,
            0L,
        ).toLongArray()
    }

    private fun extractVideoWithRetriever(source: String, timestampsUs: LongArray): Bitmap? {
        val retriever = MediaMetadataRetriever()
        var blackCandidate: Bitmap? = null
        return try {
            if (source.startsWith("content://")) {
                retriever.setDataSource(context, Uri.parse(source))
            } else {
                retriever.setDataSource(source)
            }
            for (timeUs in timestampsUs) {
                val frame = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                    try {
                        retriever.getScaledFrameAtTime(
                            timeUs,
                            MediaMetadataRetriever.OPTION_CLOSEST_SYNC,
                            maxEdgePx,
                            maxEdgePx,
                        )
                    } catch (_: Throwable) {
                        retriever.getFrameAtTime(timeUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
                    }
                } else {
                    retriever.getFrameAtTime(timeUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
                }
                if (frame != null) {
                    if (!isMostlyBlack(frame)) {
                        blackCandidate?.recycle()
                        return frame
                    }
                    if (blackCandidate == null) blackCandidate = frame else frame.recycle()
                }
            }
            blackCandidate
        } catch (_: Throwable) {
            blackCandidate
        } finally {
            try { retriever.release() } catch (_: Throwable) {}
        }
    }

    private fun extractAudioArt(contentUri: String?, localFilePath: String?): Bitmap? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && contentUri != null) {
            val loaded = try {
                context.contentResolver.loadThumbnail(Uri.parse(contentUri), Size(maxEdgePx, maxEdgePx), null)
            } catch (_: Throwable) {
                null
            }
            if (loaded != null) return loaded
        }

        val sources = buildList {
            if (contentUri != null) add(contentUri)
            if (localFilePath != null) add(localFilePath)
        }
        for (src in sources) {
            val retriever = MediaMetadataRetriever()
            try {
                if (src.startsWith("content://")) {
                    retriever.setDataSource(context, Uri.parse(src))
                } else {
                    retriever.setDataSource(src)
                }
                val art = retriever.embeddedPicture
                if (art != null && art.isNotEmpty()) {
                    val decoded = decodeScaledBytes(art, maxEdgePx)
                    if (decoded != null) return decoded
                }
            } catch (_: Throwable) {
                // Try next source
            } finally {
                try { retriever.release() } catch (_: Throwable) {}
            }
        }

        if (contentUri != null) {
            return extractAlbumArtFromMediaStore(contentUri)
        }
        return null
    }

    private fun extractAlbumArtFromMediaStore(audioContentUri: String): Bitmap? {
        return try {
            val uri = Uri.parse(audioContentUri)
            val albumId = context.contentResolver.query(
                uri,
                arrayOf(MediaStore.Audio.Media.ALBUM_ID),
                null,
                null,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) cursor.getLong(0) else -1L
            } ?: -1L
            if (albumId <= 0L) return null

            val albumArtUri = ContentUris.withAppendedId(
                Uri.parse("content://media/external/audio/albumart"),
                albumId,
            )
            val bytes = context.contentResolver.openInputStream(albumArtUri)?.use { it.readBytes() }
                ?: return null
            if (bytes.isEmpty()) null else decodeScaledBytes(bytes, maxEdgePx)
        } catch (_: Throwable) {
            null
        }
    }

    private fun decodeScaledBytes(bytes: ByteArray, maxEdge: Int): Bitmap? {
        return try {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
            val w = bounds.outWidth
            val h = bounds.outHeight
            if (w <= 0 || h <= 0) return null
            var sample = 1
            while (max(w, h) / (sample * 2) >= maxEdge) {
                sample *= 2
            }
            val opts = BitmapFactory.Options().apply { inSampleSize = sample }
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, opts)
        } catch (_: Throwable) {
            null
        }
    }

    private fun downscaleIfNeeded(src: Bitmap): Bitmap {
        val longest = max(src.width, src.height)
        if (longest <= maxEdgePx || src.width <= 0 || src.height <= 0) return src
        val ratio = maxEdgePx.toFloat() / longest.toFloat()
        val dstW = max(1, (src.width * ratio).toInt())
        val dstH = max(1, (src.height * ratio).toInt())
        return try {
            Bitmap.createScaledBitmap(src, dstW, dstH, true)
        } catch (_: Throwable) {
            src
        }
    }

    private fun isMostlyBlack(bitmap: Bitmap): Boolean {
        val w = bitmap.width
        val h = bitmap.height
        if (w < 8 || h < 8) return false
        var darkCount = 0
        var total = 0
        val steps = 8
        for (ix in 1..steps) {
            val x = (w * ix) / (steps + 1)
            for (iy in 1..steps) {
                val y = (h * iy) / (steps + 1)
                val p = bitmap.getPixel(x, y)
                val luma = (Color.red(p) * 3 + Color.green(p) * 6 + Color.blue(p)) / 10
                if (luma < 16) darkCount++
                total++
            }
        }
        return total > 0 && darkCount >= (total * 92) / 100
    }

    private fun sha256(input: String): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(input.toByteArray())
        return digest.joinToString("") { "%02x".format(it) }.take(32)
    }
}
