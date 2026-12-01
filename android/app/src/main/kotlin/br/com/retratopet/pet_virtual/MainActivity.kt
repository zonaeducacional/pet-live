package br.com.retratopet.pet_virtual

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import android.os.Build
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val settings by lazy { getSharedPreferences("pet_music", MODE_PRIVATE) }
    private var notificationRequest: (() -> Unit)? = null
    private var music: MediaPlayer? = null
    private var petSounds: SoundPool? = null
    private val animalSamples = mutableMapOf<String, Int>()
    private val loadedSamples = mutableSetOf<Int>()
    private var petStream = 0
    private var prepared = false
    private var foreground = false
    private val muted: Boolean get() = settings.getBoolean("muted", false)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        preparePetSounds()
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "pet_virtual/storage"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "directory" -> result.success(noBackupFilesDir.path)
                "reminderTime" -> result.success(PetReminder.minutes(this).takeIf { it >= 0 })
                "reminderExactAccess" -> result.success(PetReminder.canScheduleExactly(this))
                "requestExactReminder" -> {
                    if (!PetReminder.canScheduleExactly(this) && Build.VERSION.SDK_INT >= 31) {
                        try {
                            startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                Uri.parse("package:$packageName")))
                        } catch (_: android.content.ActivityNotFoundException) {
                            result.error("alarm_settings", "Unavailable", null)
                            return@setMethodCallHandler
                        }
                    }
                    result.success(null)
                }
                "testReminderSound" -> withNotificationPermission(
                    { result.success("blocked") },
                    { result.success(PetReminder.testSound(this)) },
                )
                "reminderSoundSettings" -> {
                    try {
                        PetReminder.openSoundSettings(this)
                        result.success(null)
                    } catch (_: android.content.ActivityNotFoundException) {
                        result.error("sound_settings", "Unavailable", null)
                    }
                }
                "setReminderTime" -> {
                    val minutes = call.arguments as? Int
                    if (minutes == null || minutes !in -1..1439) {
                        result.error("reminder_time", "Invalid time", null)
                    } else {
                        setReminderTime(minutes, result)
                    }
                }
                "musicMuted" -> result.success(muted)
                "setMusicMuted" -> {
                    val value = call.arguments as? Boolean
                    if (value == null) {
                        result.error("music_mute", "Expected a boolean", null)
                    } else {
                        settings.edit().putBoolean("muted", value).apply()
                        updateMusic()
                        if (value) stopPetSound()
                        result.success(null)
                    }
                }
                "playPetSound" -> {
                    val species = call.arguments as? String
                    if (species == null) {
                        result.error("pet_sound", "Expected a species", null)
                    } else {
                        playPetSound(species)
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun setReminderTime(minutes: Int, result: MethodChannel.Result) {
        if (minutes < 0) {
            PetReminder.setMinutes(this, minutes)
            result.success(true)
            return
        }
        withNotificationPermission({ result.success(false) }) {
            val allowed = getSystemService(NotificationManager::class.java).areNotificationsEnabled()
            if (allowed) PetReminder.setMinutes(this, minutes)
            result.success(allowed)
        }
    }

    private fun withNotificationPermission(busy: () -> Unit, complete: () -> Unit) {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            if (notificationRequest != null) {
                busy()
                return
            }
            notificationRequest = complete
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 21)
        } else {
            complete()
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 21) {
            val pending = notificationRequest ?: return
            notificationRequest = null
            pending()
        }
    }

    override fun onResume() {
        super.onResume()
        foreground = true
        PetReminder.refreshAlarmAccess(this)
        updateMusic()
    }

    override fun onPause() {
        foreground = false
        stopPetSound()
        updateMusic()
        super.onPause()
    }

    override fun onDestroy() {
        releaseMusic()
        petSounds?.release()
        petSounds = null
        super.onDestroy()
    }

    private fun preparePetSounds() {
        if (petSounds != null) return
        val pool = SoundPool.Builder()
            .setMaxStreams(1)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .build()
        petSounds = pool
        pool.setOnLoadCompleteListener { source, sample, status ->
            if (source === petSounds && status == 0) loadedSamples.add(sample)
        }
        val resourcesBySpecies = mapOf(
            "dog" to R.raw.pet_dog,
            "cat" to R.raw.pet_cat,
            "bird" to R.raw.pet_bird,
            "hen" to R.raw.pet_hen,
            "jaguar" to R.raw.pet_jaguar,
            "meerkat" to R.raw.pet_meerkat,
            "panda" to R.raw.pet_panda,
            "monkey" to R.raw.pet_monkey,
            "rabbit" to R.raw.pet_rabbit,
            "capybara" to R.raw.pet_capybara,
            "fox" to R.raw.pet_fox,
        )
        for ((species, resource) in resourcesBySpecies) {
            animalSamples[species] = pool.load(this, resource, 1)
        }
    }

    private fun playPetSound(species: String) {
        if (!foreground || muted) return
        val sample = animalSamples[species] ?: return
        if (sample !in loadedSamples) return
        stopPetSound()
        petStream = petSounds?.play(sample, 0.54f, 0.54f, 1, 0, 1f) ?: 0
    }

    private fun stopPetSound() {
        if (petStream != 0) petSounds?.stop(petStream)
        petStream = 0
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
