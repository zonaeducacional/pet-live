package br.com.retratopet.pet_virtual

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONObject
import java.io.File
import java.util.Calendar

class PetReminder : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val fired = intent.action == ACTION
        val lastAlert = settings(context).getLong("lastAlert", 0)
        schedule(context)
        if (fired && minutes(context) >= 0 && !sameDay(lastAlert)) {
            val needs = currentNeeds(context) ?: return
            if (post(context, 1, "Hora de cuidar dos bichinhos", needs) != "blocked") {
                settings(context).edit().putLong("lastAlert", System.currentTimeMillis()).apply()
            }
        }
    }

    companion object {
        private const val CHANNEL = "pet_daily_care"
        private const val ACTION = "br.com.retratopet.pet_virtual.DAILY_CARE"
        private fun settings(context: Context) =
            context.getSharedPreferences("pet_reminders", Context.MODE_PRIVATE)

        fun minutes(context: Context): Int = settings(context).getInt("minutes", -1)

        fun setMinutes(context: Context, minutes: Int) {
            settings(context).edit().putInt("minutes", minutes).apply()
            schedule(context)
            if (minutes < 0) context.getSystemService(NotificationManager::class.java).cancel(1)
        }

        fun canScheduleExactly(context: Context): Boolean =
            Build.VERSION.SDK_INT < 31 ||
                context.getSystemService(AlarmManager::class.java)?.canScheduleExactAlarms() == true

        fun refreshAlarmAccess(context: Context) {
            if (minutes(context) >= 0 &&
                settings(context).getBoolean("scheduledExactly", false) != canScheduleExactly(context)
            ) {
                schedule(context)
            }
        }

        fun testSound(context: Context): String =
            post(context, 2, "Teste do sino do Pet Live", "Esta é uma notificação de teste.")

        fun openSoundSettings(context: Context) {
            val action = if (Build.VERSION.SDK_INT >= 26) {
                android.provider.Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS
            } else {
                android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS
            }
            val intent = Intent(action)
            if (Build.VERSION.SDK_INT >= 26) {
                val manager = context.getSystemService(NotificationManager::class.java)
                createChannel(manager)
                intent.putExtra(android.provider.Settings.EXTRA_APP_PACKAGE, context.packageName)
                intent.putExtra(android.provider.Settings.EXTRA_CHANNEL_ID, CHANNEL)
            } else {
                intent.data = android.net.Uri.parse("package:${context.packageName}")
            }
            context.startActivity(intent)
        }

        private fun createChannel(manager: NotificationManager) {
            if (Build.VERSION.SDK_INT >= 26) {
                manager.createNotificationChannel(
                    NotificationChannel(CHANNEL, "Lembrete diário", NotificationManager.IMPORTANCE_DEFAULT)
                )
            }
        }

        private fun post(context: Context, id: Int, title: String, message: String): String {
            val manager = context.getSystemService(NotificationManager::class.java) ?: return "blocked"
            if (!manager.areNotificationsEnabled()) return "blocked"
            createChannel(manager)
            val silent = if (Build.VERSION.SDK_INT >= 26) {
                val channel = manager.getNotificationChannel(CHANNEL) ?: return "blocked"
                if (channel.importance == NotificationManager.IMPORTANCE_NONE) return "blocked"
                channel.importance < NotificationManager.IMPORTANCE_DEFAULT || channel.sound == null
            } else {
                false
            }
            val openApp = PendingIntent.getActivity(
                context, 1, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
            val builder = if (Build.VERSION.SDK_INT >= 26) {
                Notification.Builder(context, CHANNEL)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context).setDefaults(Notification.DEFAULT_SOUND)
            }
            return try {
                manager.notify(id, builder.setSmallIcon(android.R.drawable.ic_popup_reminder)
                    .setContentTitle(title)
                    .setContentText(message)
                    .setStyle(Notification.BigTextStyle().bigText(message))
                    .setContentIntent(openApp)
                    .setAutoCancel(true)
                    .build())
                if (silent) "silent" else "posted"
            } catch (_: SecurityException) {
                "blocked"
            }
        }

        private fun sameDay(timestamp: Long): Boolean {
            val previous = Calendar.getInstance().apply { timeInMillis = timestamp }
            val today = Calendar.getInstance()
            return previous.get(Calendar.YEAR) == today.get(Calendar.YEAR) &&
                previous.get(Calendar.DAY_OF_YEAR) == today.get(Calendar.DAY_OF_YEAR)
        }

        fun schedule(context: Context) {
            val alarms = context.getSystemService(AlarmManager::class.java) ?: return
            val broadcast = PendingIntent.getBroadcast(
                context, 0, Intent(context, PetReminder::class.java).setAction(ACTION),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
            alarms.cancel(broadcast)
            val minutes = minutes(context)
            if (minutes < 0) return
            val next = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, minutes / 60)
                set(Calendar.MINUTE, minutes % 60)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DATE, 1)
            }
            if (canScheduleExactly(context)) {
                try {
                    alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.timeInMillis, broadcast)
                    settings(context).edit().putBoolean("scheduledExactly", true).apply()
                    return
                } catch (_: SecurityException) {
                    // Access can change between the check and scheduling.
                }
            }
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.timeInMillis, broadcast)
            settings(context).edit().putBoolean("scheduledExactly", false).apply()
        }

        private fun currentNeeds(context: Context): String? {
            val pets = try {
                JSONObject(File(context.noBackupFilesDir, "pet.json").readText()).getJSONArray("pets")
            } catch (_: Exception) {
                return null
            }
            val now = System.currentTimeMillis()
            var hungry = 0
            var lonely = 0
            var tired = 0
            for (index in 0 until pets.length()) {
                val pet = pets.optJSONObject(index) ?: continue
                if (pet.optBoolean("sleeping") && pet.optLong("wakeDue", Long.MAX_VALUE) > now) continue
                if (pet.optLong("mealDue", Long.MAX_VALUE) <= now) hungry++
                if (pet.optLong("companyDue", Long.MAX_VALUE) <= now) lonely++
                if (pet.optLong("sleepDue", Long.MAX_VALUE) <= now) tired++
            }
            val categories = listOfNotNull(
                if (hungry > 0) "$hungry com fome" else null,
                if (lonely > 0) "$lonely querendo companhia" else null,
                if (tired > 0) "$tired com sono" else null
            )
            return if (categories.isEmpty()) null else categories.joinToString(" · ")
        }
    }
}
