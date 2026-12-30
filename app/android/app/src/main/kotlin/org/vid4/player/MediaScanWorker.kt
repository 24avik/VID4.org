package org.vid4.player

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters

/**
 * WorkManager worker that refreshes MediaStore metadata in the background without blocking UI.
 */
class MediaScanWorker(
    appContext: Context,
    workerParams: WorkerParameters,
) : CoroutineWorker(appContext, workerParams) {

    override suspend fun doWork(): Result {
        return try {
            val scanner = MediaStoreScanner(applicationContext)
            scanner.scanAllMedia()
            Result.success()
        } catch (_: Throwable) {
            Result.retry()
        }
    }
}
