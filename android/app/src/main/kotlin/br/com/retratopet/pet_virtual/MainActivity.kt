package br.com.retratopet.pet_virtual

import android.media.AudioAttributes
import android.media.MediaPlayer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val settings by lazy { getSharedPreferences("pet_music", MODE_PRIVATE) }
    private var music: MediaPlayer? = null
    private var prepared = false
    private var foreground = false
    private val muted: Boolean get() = settings.getBoolean("muted", false)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "pet_virtual/storage"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "directory" -> result.success(noBackupFilesDir.path)
                "musicMuted" -> result.success(muted)
                "setMusicMuted" -> {
                    val value = call.arguments as? Boolean
                    if (value == null) {
                        result.error("music_mute", "Expected a boolean", null)
                    } else {
                        settings.edit().putBoolean("muted", value).apply()
                        updateMusic()
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        foreground = true
        updateMusic()
    }

    override fun onPause() {
        foreground = false
        updateMusic()
        super.onPause()
    }

    override fun onDestroy() {
        releaseMusic()
        super.onDestroy()
    }

    private fun updateMusic() {
        val shouldPlay = foreground && !muted
        try {
            val player = music
            if (player == null) {
                if (shouldPlay) prepareMusic()
            } else if (prepared) {
                if (shouldPlay && !player.isPlaying) player.start()
                if (!shouldPlay && player.isPlaying) player.pause()
            }
        } catch (error: IllegalStateException) {
            releaseMusic()
            android.util.Log.w("RetratoPet", "Unable to update background music", error)
        }
    }

    private fun prepareMusic() {
        val player = MediaPlayer()
        music = player
        try {
            player.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            checkNotNull(resources.openRawResourceFd(R.raw.happy_happy_music)).use { file ->
                player.setDataSource(file.fileDescriptor, file.startOffset, file.length)
            }
            player.setOnPreparedListener { ready ->
                if (music !== ready) return@setOnPreparedListener
                ready.isLooping = true
                ready.setVolume(0.15f, 0.15f)
                prepared = true
                updateMusic()
            }
            player.setOnErrorListener { failed, what, extra ->
                if (music === failed) {
                    android.util.Log.w("RetratoPet", "Background music error: $what/$extra")
                    releaseMusic()
                }
                true
            }
            player.prepareAsync()
        } catch (error: Exception) {
            releaseMusic()
            android.util.Log.w("RetratoPet", "Unable to prepare background music", error)
        }
    }

    private fun releaseMusic() {
        val player = music
        music = null
        prepared = false
        player?.setOnPreparedListener(null)
        player?.setOnErrorListener(null)
        player?.release()
    }
}
