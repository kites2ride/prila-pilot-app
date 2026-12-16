package com.prila.pilot

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the incoming-ride alarm (`com.prila.pilot/ride_alarm`): loops res/raw/ride_request on the
 * ALARM stream at full volume with repeating vibration, so a request is heard on Silent / low volume.
 */
class MainActivity : FlutterActivity() {
    private var player: MediaPlayer? = null
    private var focusRequest: AudioFocusRequest? = null
    private var savedAlarmVolume: Int? = null

    private val audioManager get() = getSystemService(Context.AUDIO_SERVICE) as AudioManager

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startRideAlarm" -> {
                    startRideAlarm()
                    result.success(null)
                }
                "stopRideAlarm" -> {
                    stopRideAlarm()
                    result.success(null)
                }
                "hasDndAccess" -> result.success(hasDndAccess())
                "requestDndAccess" -> {
                    startActivity(
                        Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun hasDndAccess(): Boolean {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return nm.isNotificationPolicyAccessGranted
    }

    private fun startRideAlarm() {
        if (player?.isPlaying == true) return // already ringing: keep the first saved volume
        val am = audioManager
        // Only remember the volume the pilot had; never overwrite it with our boosted one.
        if (savedAlarmVolume == null) savedAlarmVolume = am.getStreamVolume(AudioManager.STREAM_ALARM)

        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attrs)
                .build()
            focusRequest = req
            am.requestAudioFocus(req)
        } else {
            @Suppress("DEPRECATION")
            am.requestAudioFocus(null, AudioManager.STREAM_ALARM, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
        }

        try {
            am.setStreamVolume(AudioManager.STREAM_ALARM, am.getStreamMaxVolume(AudioManager.STREAM_ALARM), 0)
        } catch (_: SecurityException) {
            // DND policy access not granted: play at whatever the alarm volume is.
        } catch (_: RuntimeException) {
        }

        try {
            val mp = MediaPlayer.create(this, R.raw.ride_request, attrs, am.generateAudioSessionId()) ?: return
            mp.isLooping = true
            mp.setVolume(1.0f, 1.0f)
            mp.start()
            player = mp
        } catch (_: Exception) {
            player = null
        }
        startVibration()
    }

    private fun vibrator(): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }

    private fun startVibration() {
        val v = vibrator() ?: return
        val pattern = longArrayOf(0, 600, 300, 600, 300, 600, 900)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            v.vibrate(VibrationEffect.createWaveform(pattern, 0))
        } else {
            @Suppress("DEPRECATION")
            v.vibrate(pattern, 0)
        }
    }

    private fun stopRideAlarm() {
        player?.let {
            try {
                if (it.isPlaying) it.stop()
            } catch (_: IllegalStateException) {
            }
            it.release()
        }
        player = null
        vibrator()?.cancel()
        val am = audioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focusRequest?.let { am.abandonAudioFocusRequest(it) }
        } else {
            @Suppress("DEPRECATION")
            am.abandonAudioFocus(null)
        }
        focusRequest = null
        savedAlarmVolume?.let {
            try {
                am.setStreamVolume(AudioManager.STREAM_ALARM, it, 0)
            } catch (_: SecurityException) {
            } catch (_: RuntimeException) {
            }
        }
        savedAlarmVolume = null
    }

    override fun onDestroy() {
        stopRideAlarm() // restore the pilot's own alarm volume if the app closes while ringing
        super.onDestroy()
    }

    companion object {
        const val CHANNEL = "com.prila.pilot/ride_alarm"
    }
}
