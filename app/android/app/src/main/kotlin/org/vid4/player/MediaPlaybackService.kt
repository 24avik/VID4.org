package org.vid4.player

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.IBinder
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/**
 * Foreground Android media playback service displaying a persistent status bar &
 * lock-screen notification (MediaStyle + MediaSession) so users can control audio or
 * background video playback even when the app is minimized or closed.
 */
class MediaPlaybackService : Service() {

    companion object {
        const val CHANNEL_ID = "vid4_playback_channel"
        const val NOTIFICATION_ID = 4102

        const val ACTION_UPDATE = "org.vid4.action.UPDATE"
        const val ACTION_HIDE = "org.vid4.action.HIDE"
        const val ACTION_PLAY = "org.vid4.action.PLAY"
        const val ACTION_PAUSE = "org.vid4.action.PAUSE"
        const val ACTION_TOGGLE = "org.vid4.action.TOGGLE"
        const val ACTION_PREV = "org.vid4.action.PREV"
        const val ACTION_NEXT = "org.vid4.action.NEXT"
        const val ACTION_STOP = "org.vid4.action.STOP"
        const val ACTION_SET_FOREGROUND = "org.vid4.action.SET_FOREGROUND"
        const val ACTION_SET_ISLAND_ENABLED = "org.vid4.action.SET_ISLAND_ENABLED"
        const val ACTION_SET_ISLAND_DOCK = "org.vid4.action.SET_ISLAND_DOCK"

        const val EXTRA_TITLE = "title"
        const val EXTRA_SUBTITLE = "subtitle"
        const val EXTRA_IS_PLAYING = "isPlaying"
        const val EXTRA_DURATION_MS = "durationMs"
        const val EXTRA_POSITION_MS = "positionMs"
        const val EXTRA_MEDIA_KIND = "mediaKind" // "audio" | "video"
        const val EXTRA_IS_PRIVATE = "isPrivate"
        const val EXTRA_FOREGROUND = "inForeground"
        const val EXTRA_ISLAND_ENABLED = "islandEnabled"
        const val EXTRA_ISLAND_DOCK = "islandDock"

        const val PREFS_NAME = "vid4_native_prefs"
        const val PREF_DYNAMIC_ISLAND = "dynamic_island_enabled"
        const val PREF_ISLAND_DOCK = "dynamic_island_dock_on_camera"

        @Volatile
        var actionListener: ((action: String, positionMs: Long?) -> Unit)? = null

        @Volatile
        var lastKind: String = "audio"

        @Volatile
        var isAppForeground: Boolean = true

        @Volatile
        var hasActiveMedia: Boolean = false

        fun update(
            context: Context,
            title: String,
            subtitle: String,
            isPlaying: Boolean,
            durationMs: Long,
            positionMs: Long,
            mediaKind: String,
            isPrivate: Boolean = false,
        ) {
            lastKind = mediaKind
            hasActiveMedia = true
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_UPDATE
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_SUBTITLE, subtitle)
                putExtra(EXTRA_IS_PLAYING, isPlaying)
                putExtra(EXTRA_DURATION_MS, durationMs)
                putExtra(EXTRA_POSITION_MS, positionMs)
                putExtra(EXTRA_MEDIA_KIND, mediaKind)
                putExtra(EXTRA_IS_PRIVATE, isPrivate)
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && isPlaying) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (_: Throwable) {
                try {
                    context.startService(intent)
                } catch (_: Throwable) {}
            }
        }

        fun setAppForeground(context: Context, inForeground: Boolean) {
            isAppForeground = inForeground
            if (!hasActiveMedia) return
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_SET_FOREGROUND
                putExtra(EXTRA_FOREGROUND, inForeground)
            }
            try {
                context.startService(intent)
            } catch (_: Throwable) {}
        }

        fun setDynamicIslandEnabled(context: Context, enabled: Boolean) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(PREF_DYNAMIC_ISLAND, enabled)
                .apply()
            if (!hasActiveMedia) return
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_SET_ISLAND_ENABLED
                putExtra(EXTRA_ISLAND_ENABLED, enabled)
            }
            try {
                context.startService(intent)
            } catch (_: Throwable) {}
        }

        fun setDynamicIslandDockEnabled(context: Context, dockEnabled: Boolean) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(PREF_ISLAND_DOCK, dockEnabled)
                .apply()
            if (!hasActiveMedia) return
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_SET_ISLAND_DOCK
                putExtra(EXTRA_ISLAND_DOCK, dockEnabled)
            }
            try {
                context.startService(intent)
            } catch (_: Throwable) {}
        }

        fun hide(context: Context) {
            hasActiveMedia = false
            val intent = Intent(context, MediaPlaybackService::class.java).apply {
                action = ACTION_HIDE
            }
            try {
                context.startService(intent)
            } catch (_: Throwable) {}
        }
    }

    private var mediaSession: MediaSession? = null
    private var cachedLargeIcon: android.graphics.Bitmap? = null
    private var islandOverlay: DynamicIslandOverlay? = null
    private var currentTitle: String = "Vid4.org"
    private var currentSubtitle: String = "Playing offline"
    private var currentIsPlaying: Boolean = false
    private var currentDurationMs: Long = 0L
    private var currentPositionMs: Long = 0L
    private var currentKind: String = "audio"
    private var currentIsPrivate: Boolean = false
    private var isForeground: Boolean = false
    private var islandDismissedForTitle: String? = null
    private var islandWasShowing: Boolean = false
    private var dynamicIslandEnabled: Boolean = true
    private var islandDockEnabled: Boolean = true

    override fun onCreate() {
        super.onCreate()
        createChannel()
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        dynamicIslandEnabled = prefs.getBoolean(PREF_DYNAMIC_ISLAND, true)
        islandDockEnabled = prefs.getBoolean(PREF_ISLAND_DOCK, true)
        islandOverlay = DynamicIslandOverlay(
            context = applicationContext,
            onAction = { action, posMs -> actionListener?.invoke(action, posMs) },
            onDismiss = {
                islandDismissedForTitle = currentTitle
                islandWasShowing = false
            },
        )
        cachedLargeIcon = try {
            val drawable = ContextCompat.getDrawable(this, R.drawable.launch_logo)
            if (drawable != null) {
                val bmp = Bitmap.createBitmap(192, 192, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(bmp)
                drawable.setBounds(0, 0, canvas.width, canvas.height)
                drawable.draw(canvas)
                bmp
            } else {
                null
            }
        } catch (_: Throwable) {
            null
        }
        mediaSession = MediaSession(this, "Vid4Session").apply {
            setCallback(object : MediaSession.Callback() {
                override fun onPlay() {
                    actionListener?.invoke("play", null)
                }

                override fun onPause() {
                    actionListener?.invoke("pause", null)
                }

                override fun onSkipToNext() {
                    actionListener?.invoke("next", null)
                }

                override fun onSkipToPrevious() {
                    actionListener?.invoke("previous", null)
                }

                override fun onStop() {
                    actionListener?.invoke("stop", null)
                    stopAndDismiss()
                }

                override fun onSeekTo(pos: Long) {
                    actionListener?.invoke("seek", pos)
                }
            })
            isActive = true
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_UPDATE -> {
                val nextTitle = intent.getStringExtra(EXTRA_TITLE) ?: currentTitle
                if (nextTitle != currentTitle) {
                    islandDismissedForTitle = null
                }
                currentTitle = nextTitle
                currentSubtitle = intent.getStringExtra(EXTRA_SUBTITLE) ?: currentSubtitle
                currentIsPlaying = intent.getBooleanExtra(EXTRA_IS_PLAYING, false)
                currentDurationMs = intent.getLongExtra(EXTRA_DURATION_MS, 0L)
                currentPositionMs = intent.getLongExtra(EXTRA_POSITION_MS, 0L)
                currentKind = intent.getStringExtra(EXTRA_MEDIA_KIND) ?: lastKind
                currentIsPrivate = intent.getBooleanExtra(EXTRA_IS_PRIVATE, false)
                hasActiveMedia = true
                updateSessionAndNotification()
                syncDynamicIsland()
            }
            ACTION_SET_FOREGROUND -> {
                isAppForeground = intent.getBooleanExtra(EXTRA_FOREGROUND, isAppForeground)
                if (isAppForeground) {
                    islandDismissedForTitle = null
                    islandWasShowing = false
                }
                syncDynamicIsland()
            }
            ACTION_SET_ISLAND_ENABLED -> {
                dynamicIslandEnabled = intent.getBooleanExtra(EXTRA_ISLAND_ENABLED, true)
                if (!dynamicIslandEnabled) {
                    islandWasShowing = false
                }
                syncDynamicIsland()
            }
            ACTION_SET_ISLAND_DOCK -> {
                islandDockEnabled = intent.getBooleanExtra(EXTRA_ISLAND_DOCK, true)
                syncDynamicIsland()
            }
            ACTION_PLAY -> actionListener?.invoke("play", null)
            ACTION_PAUSE -> actionListener?.invoke("pause", null)
            ACTION_TOGGLE -> actionListener?.invoke("toggle", null)
            ACTION_PREV -> actionListener?.invoke("previous", null)
            ACTION_NEXT -> actionListener?.invoke("next", null)
            ACTION_STOP -> {
                actionListener?.invoke("stop", null)
                stopAndDismiss()
            }
            ACTION_HIDE -> stopAndDismiss()
        }
        return if (currentIsPlaying) START_STICKY else START_NOT_STICKY
    }

    private fun syncDynamicIsland() {
        val overlay = islandOverlay ?: return
        val shouldShow = !isAppForeground &&
            dynamicIslandEnabled &&
            hasActiveMedia &&
            islandDismissedForTitle != currentTitle &&
            (currentIsPlaying || islandWasShowing) &&
            overlay.canDrawOverlays()

        if (shouldShow) {
            islandWasShowing = true
            overlay.showOrUpdate(
                title = if (currentIsPrivate) "Private ${if (currentKind == "video") "Video" else "Audio"}" else currentTitle,
                subtitle = if (currentIsPrivate) "Vid4.org Vault" else currentSubtitle,
                isPlaying = currentIsPlaying,
                durationMs = currentDurationMs,
                positionMs = currentPositionMs,
                mediaKind = currentKind,
                dockEnabled = islandDockEnabled,
            )
        } else {
            if (isAppForeground || !dynamicIslandEnabled || !hasActiveMedia) {
                islandWasShowing = false
            }
            overlay.hide()
        }
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        // If user swipes the app away while paused, clear the notification and island cleanly;
        // if playing in background, keep the notification controls alive in the status bar.
        if (!currentIsPlaying) {
            stopAndDismiss()
        }
        super.onTaskRemoved(rootIntent)
    }

    private fun updateSessionAndNotification() {
        val session = mediaSession ?: return
        session.setMetadata(
            MediaMetadata.Builder()
                .putString(MediaMetadata.METADATA_KEY_TITLE, currentTitle)
                .putString(MediaMetadata.METADATA_KEY_ARTIST, currentSubtitle)
                .putLong(MediaMetadata.METADATA_KEY_DURATION, currentDurationMs.coerceAtLeast(0L))
                .build()
        )

        val stateActions = PlaybackState.ACTION_PLAY or
            PlaybackState.ACTION_PAUSE or
            PlaybackState.ACTION_PLAY_PAUSE or
            PlaybackState.ACTION_SKIP_TO_PREVIOUS or
            PlaybackState.ACTION_SKIP_TO_NEXT or
            PlaybackState.ACTION_STOP or
            PlaybackState.ACTION_SEEK_TO

        session.setPlaybackState(
            PlaybackState.Builder()
                .setActions(stateActions)
                .setState(
                    if (currentIsPlaying) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED,
                    currentPositionMs.coerceAtLeast(0L),
                    if (currentIsPlaying) 1.0f else 0.0f,
                )
                .build()
        )

        val notification = buildNotification(session)
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (currentIsPlaying && !isForeground) {
            try {
                val fgType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                } else {
                    0
                }
                ServiceCompat.startForeground(this, NOTIFICATION_ID, notification, fgType)
                isForeground = true
            } catch (_: Throwable) {
                nm.notify(NOTIFICATION_ID, notification)
            }
        } else {
            nm.notify(NOTIFICATION_ID, notification)
            if (!currentIsPlaying && isForeground) {
                // Keep notification visible & dismissible when paused so user can resume from status bar.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    stopForeground(STOP_FOREGROUND_DETACH)
                } else {
                    @Suppress("DEPRECATION")
                    stopForeground(false)
                }
                isForeground = false
            }
        }
    }

    private fun buildNotification(session: MediaSession): Notification {
        val openAppIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("openKind", currentKind)
        }
        val contentPi = PendingIntent.getActivity(
            this,
            0,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val prevPi = serviceActionPi(ACTION_PREV, 1)
        val togglePi = serviceActionPi(ACTION_TOGGLE, 2)
        val nextPi = serviceActionPi(ACTION_NEXT, 3)
        val stopPi = serviceActionPi(ACTION_STOP, 4)

        val largeIcon = cachedLargeIcon

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        builder
            .setSmallIcon(R.drawable.ic_stat_vid4)
            .setColor(0xFFE11D48.toInt())
            .setLargeIcon(largeIcon)
            .setContentTitle(currentTitle)
            .setContentText(currentSubtitle)
            .setContentIntent(contentPi)
            .setDeleteIntent(stopPi)
            .setVisibility(
                if (currentIsPrivate) Notification.VISIBILITY_PRIVATE
                else Notification.VISIBILITY_PUBLIC
            )
            .setOngoing(currentIsPlaying)
            .setOnlyAlertOnce(true)
            .addAction(
                Notification.Action.Builder(
                    android.R.drawable.ic_media_previous,
                    "Previous",
                    prevPi,
                ).build()
            )
            .addAction(
                Notification.Action.Builder(
                    if (currentIsPlaying) android.R.drawable.ic_media_pause
                    else android.R.drawable.ic_media_play,
                    if (currentIsPlaying) "Pause" else "Play",
                    togglePi,
                ).build()
            )
            .addAction(
                Notification.Action.Builder(
                    android.R.drawable.ic_media_next,
                    "Next",
                    nextPi,
                ).build()
            )
            .addAction(
                Notification.Action.Builder(
                    android.R.drawable.ic_menu_close_clear_cancel,
                    "Close",
                    stopPi,
                ).build()
            )
            .setStyle(
                Notification.MediaStyle()
                    .setMediaSession(session.sessionToken)
                    .setShowActionsInCompactView(0, 1, 2)
            )

        return builder.build()
    }

    private fun serviceActionPi(actionName: String, requestCode: Int): PendingIntent {
        val intent = Intent(this, MediaPlaybackService::class.java).apply {
            action = actionName
        }
        return PendingIntent.getService(
            this,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun stopAndDismiss() {
        currentIsPlaying = false
        hasActiveMedia = false
        islandWasShowing = false
        islandDismissedForTitle = null
        islandOverlay?.hide()
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.cancel(NOTIFICATION_ID)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        isForeground = false
        stopSelf()
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Media Playback",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Controls for playing music and background video"
                setShowBadge(false)
                lockscreenVisibility = Notification.VISIBILITY_PRIVATE
            }
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(channel)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        hasActiveMedia = false
        islandOverlay?.release()
        islandOverlay = null
        mediaSession?.isActive = false
        mediaSession?.release()
        mediaSession = null
        super.onDestroy()
    }
}
