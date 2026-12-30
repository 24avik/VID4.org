package org.vid4.player

import android.app.Activity
import android.app.PictureInPictureParams
import android.content.Context
import android.media.AudioManager
import android.media.audiofx.BassBoost
import android.media.audiofx.Equalizer
import android.media.audiofx.Virtualizer
import android.os.Build
import android.util.Rational

/**
 * Handles Android-specific system controls: window brightness, media stream volume,
 * Picture-in-Picture, and optional hardware AudioEffect DSP.
 */
class SystemControlBridge(private val activity: Activity) {

    private val audioManager: AudioManager
        get() = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    private var equalizer: Equalizer? = null
    private var bassBoost: BassBoost? = null
    private var virtualizer: Virtualizer? = null

    fun setBrightness(level: Double) {
        val clamped = level.coerceIn(0.01, 1.0).toFloat()
        activity.runOnUiThread {
            val attrs = activity.window.attributes
            attrs.screenBrightness = clamped
            activity.window.attributes = attrs
        }
    }

    fun getBrightness(): Double {
        val current = activity.window.attributes.screenBrightness
        return if (current >= 0f) current.toDouble() else 0.5
    }

    fun setVolume(level: Double) {
        val max = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        val target = (level.coerceIn(0.0, 1.0) * max).toInt()
        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, target, 0)
    }

    fun getVolume(): Double {
        val max = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
        val current = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC)
        return current.toDouble() / max.toDouble()
    }

    fun enterPictureInPicture(aspectWidth: Int, aspectHeight: Int): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val w = aspectWidth.coerceIn(1, 239)
        val h = aspectHeight.coerceIn(1, 100)
        val params = PictureInPictureParams.Builder()
            .setAspectRatio(Rational(w, h))
            .build()
        return activity.enterPictureInPictureMode(params)
    }

    fun applyAudioEffects(
        sessionId: Int,
        enabled: Boolean,
        bassStrength: Int,
        virtualizerStrength: Int,
    ) {
        if (sessionId <= 0) return
        try {
            if (equalizer == null) {
                equalizer = Equalizer(0, sessionId)
            }
            if (bassBoost == null) {
                bassBoost = BassBoost(0, sessionId)
            }
            if (virtualizer == null) {
                virtualizer = Virtualizer(0, sessionId)
            }
            equalizer?.enabled = enabled
            bassBoost?.enabled = enabled
            virtualizer?.enabled = enabled
            bassBoost?.setStrength(bassStrength.coerceIn(0, 1000).toShort())
            virtualizer?.setStrength(virtualizerStrength.coerceIn(0, 1000).toShort())
        } catch (_: Throwable) {
            // Device audio output may not support hardware AudioEffect sessions;
            // mpv software DSP equalizer remains the cross-platform primary path.
        }
    }

    fun release() {
        equalizer?.release()
        bassBoost?.release()
        virtualizer?.release()
        equalizer = null
        bassBoost = null
        virtualizer = null
    }
}
