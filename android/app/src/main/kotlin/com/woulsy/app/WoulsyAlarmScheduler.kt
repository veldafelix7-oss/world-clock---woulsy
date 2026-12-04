package com.woulsy.app

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale

object WoulsyAlarmScheduler {
    private const val PREFS = "woulsy_native_alarms"
    private const val PREFIX = "alarm_"
    const val EXTRA_ID = "woulsy_alarm_id"
    const val EXTRA_ACTION = "woulsy_alarm_action"
    const val FIRE = "fire"
    const val SNOOZE_FIRE = "snooze_fire"
    const val SNOOZE_ACTION = "snooze_action"
    const val DISMISS_ACTION = "dismiss_action"

    fun schedule(context: Context, args: Map<*, *>) {
        val id = (args["id"] as? Number)?.toInt() ?: error("Missing alarm ID")
        val hour = (args["hour"] as? Number)?.toInt() ?: error("Missing alarm hour")
        val minute = (args["minute"] as? Number)?.toInt() ?: error("Missing alarm minute")
        require(hour in 0..23 && minute in 0..59) { "Invalid alarm time" }
        if (Build.VERSION.SDK_INT >= 33 && ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            throw IllegalStateException("Izinkan notifikasi Woulsy di Pengaturan Android")
        }
        val days = args["repeatDays"] as? List<*> ?: emptyList<Any>()
        val obj = JSONObject()
            .put("id", id)
            .put("hour", hour)
            .put("minute", minute)
            .put("label", args["label"] as? String ?: "")
            .put("snoozeMinutes", ((args["snoozeMinutes"] as? Number)?.toInt() ?: 10).coerceIn(1, 60))
            .put("vibrate", args["vibrate"] as? Boolean ?: true)
            .put("enabled", args["enabled"] as? Boolean ?: true)
            .put("repeatDays", JSONArray().apply { days.forEach { put(it as? Boolean ?: false) } })
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(key(id), obj.toString()).apply()
        scheduleNext(context, obj)
    }

    fun cancel(context: Context, id: Int) {
        cancelPending(context, id, false)
        cancelPending(context, id, true)
        NotificationManagerCompat.from(context).cancel(id * 2)
        NotificationManagerCompat.from(context).cancel(id * 2 + 1)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().remove(key(id)).apply()
    }

    fun cancelAll(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.all.keys.filter { it.startsWith(PREFIX) }.forEach { storedKey ->
            val id = storedKey.removePrefix(PREFIX).toIntOrNull() ?: return@forEach
            cancelPending(context, id, false)
            cancelPending(context, id, true)
        }
        prefs.edit().clear().apply()
        NotificationManagerCompat.from(context).cancelAll()
    }

    fun restoreAfterBoot(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.all.filterKeys { it.startsWith(PREFIX) }.values.forEach { raw ->
            try {
                val obj = JSONObject(raw as String)
                if (obj.optBoolean("enabled", false)) scheduleNext(context, obj)
            } catch (_: Exception) { }
        }
    }

    fun onAlarmBroadcast(context: Context, intent: Intent) {
        val id = intent.getIntExtra(EXTRA_ID, -1)
        if (id < 0) return
        val action = intent.getStringExtra(EXTRA_ACTION) ?: FIRE
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(key(id), null) ?: return
        val alarm = try { JSONObject(raw) } catch (_: Exception) { return }

        when (action) {
            SNOOZE_ACTION -> {
                NotificationManagerCompat.from(context).cancel(id * 2)
                NotificationManagerCompat.from(context).cancel(id * 2 + 1)
                val delay = alarm.optInt("snoozeMinutes", 10).coerceIn(1, 60)
                val whenMillis = System.currentTimeMillis() + delay * 60_000L
                setExact(context, id, true, whenMillis)
                return
            }
            DISMISS_ACTION -> {
                NotificationManagerCompat.from(context).cancel(id * 2)
                NotificationManagerCompat.from(context).cancel(id * 2 + 1)
                return
            }
            SNOOZE_FIRE -> showNotification(context, alarm, true)
            else -> {
                if (!alarm.optBoolean("enabled", false)) return
                showNotification(context, alarm, false)
                if (hasRepeatDays(alarm)) {
                    scheduleNext(context, alarm)
                } else {
                    alarm.put("enabled", false)
                    context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(key(id), alarm.toString()).apply()
                }
            }
        }
    }

    private fun scheduleNext(context: Context, alarm: JSONObject) {
        if (!alarm.optBoolean("enabled", false)) return
        val next = nextOccurrence(alarm)
        setExact(context, alarm.getInt("id"), false, next.timeInMillis)
    }

    private fun nextOccurrence(alarm: JSONObject): Calendar {
        val now = Calendar.getInstance()
        val hour = alarm.getInt("hour")
        val minute = alarm.getInt("minute")
        val days = alarm.optJSONArray("repeatDays") ?: JSONArray()
        if (!hasRepeatDays(alarm)) {
            val next = (now.clone() as Calendar).apply {
                set(Calendar.HOUR_OF_DAY, hour); set(Calendar.MINUTE, minute); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
                if (!after(now)) add(Calendar.DAY_OF_YEAR, 1)
            }
            return next
        }
        for (delta in 0..7) {
            val candidate = (now.clone() as Calendar).apply {
                add(Calendar.DAY_OF_YEAR, delta)
                set(Calendar.HOUR_OF_DAY, hour); set(Calendar.MINUTE, minute); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
            }
            val mondayIndex = (candidate.get(Calendar.DAY_OF_WEEK) + 5) % 7
            if (days.optBoolean(mondayIndex, false) && candidate.after(now)) return candidate
        }
        return (now.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, 1); set(Calendar.HOUR_OF_DAY, hour); set(Calendar.MINUTE, minute); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0) }
    }

    private fun hasRepeatDays(alarm: JSONObject): Boolean {
        val days = alarm.optJSONArray("repeatDays") ?: return false
        for (i in 0 until days.length()) if (days.optBoolean(i, false)) return true
        return false
    }

    private fun setExact(context: Context, id: Int, snooze: Boolean, triggerAt: Long) {
        val manager = context.getSystemService(AlarmManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !manager.canScheduleExactAlarms()) {
            throw IllegalStateException("Izinkan Alarm tepat waktu untuk Woulsy di Pengaturan Android")
        }
        val pending = alarmPendingIntent(context, id, snooze, if (snooze) SNOOZE_FIRE else FIRE)
        manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pending)
    }

    private fun showNotification(context: Context, alarm: JSONObject, isSnooze: Boolean) {
        val id = alarm.optInt("id", -1)
        if (id < 0) return
        val vibrate = alarm.optBoolean("vibrate", true)
        val channel = if (vibrate) "woulsy_alarm_vibrate" else "woulsy_alarm_silent"
        ensureChannel(context, channel, vibrate)
        val label = alarm.optString("label", "").ifBlank { "Woulsy • Alarm" }
        val hour = alarm.optInt("hour", 0).toString().padStart(2, '0')
        val minute = alarm.optInt("minute", 0).toString().padStart(2, '0')
        val mainIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_ID, id)
        }
        val contentPending = PendingIntent.getActivity(context, id, mainIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val alarmActivityIntent = Intent(context, WoulsyFullScreenAlarmActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(EXTRA_ID, id); putExtra("alarm_label", label); putExtra("alarm_time", "$hour:$minute")
            putExtra("snooze_minutes", alarm.optInt("snoozeMinutes", 10))
        }
        val fullScreenPending = PendingIntent.getActivity(context, id * 4 + 1, alarmActivityIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val snoozePending = actionPendingIntent(context, id, SNOOZE_ACTION, 2)
        val dismissPending = actionPendingIntent(context, id, DISMISS_ACTION, 3)
        val snoozeLabel = "Tunda ${alarm.optInt("snoozeMinutes", 10)} mnt"
        val builder = NotificationCompat.Builder(context, channel)
            .setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(label)
            .setContentText("Alarm $hour:$minute${if (isSnooze) " • Ditunda" else ""}")
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setFullScreenIntent(fullScreenPending, true)
            .setContentIntent(contentPending)
            .addAction(android.R.drawable.ic_lock_idle_alarm, snoozeLabel, snoozePending)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Matikan", dismissPending)
        try {
            NotificationManagerCompat.from(context).notify(id * 2 + if (isSnooze) 1 else 0, builder.build())
        } catch (_: SecurityException) {
            // Permission may have been revoked after scheduling; don't crash the receiver.
        }
    }

    private fun ensureChannel(context: Context, id: String, vibrate: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(id) != null) return
        val channel = NotificationChannel(id, "Woulsy Alarm", NotificationManager.IMPORTANCE_HIGH).apply {
            description = "Alarm notifications from Woulsy"
            enableVibration(vibrate)
            val sound = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            setSound(sound, AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
        }
        manager.createNotificationChannel(channel)
    }

    private fun actionPendingIntent(context: Context, id: Int, action: String, code: Int): PendingIntent {
        val request = Intent(context, WoulsyAlarmReceiver::class.java).apply {
            putExtra(EXTRA_ID, id); putExtra(EXTRA_ACTION, action)
        }
        return PendingIntent.getBroadcast(context, id * 4 + code, request, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    private fun alarmPendingIntent(context: Context, id: Int, snooze: Boolean, action: String): PendingIntent {
        val request = Intent(context, WoulsyAlarmReceiver::class.java).apply {
            putExtra(EXTRA_ID, id); putExtra(EXTRA_ACTION, action)
        }
        return PendingIntent.getBroadcast(context, id * 2 + if (snooze) 1 else 0, request, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    private fun cancelPending(context: Context, id: Int, snooze: Boolean) {
        val manager = context.getSystemService(AlarmManager::class.java)
        val pending = alarmPendingIntent(context, id, snooze, if (snooze) SNOOZE_FIRE else FIRE)
        manager.cancel(pending); pending.cancel()
    }

    private fun key(id: Int) = "$PREFIX$id"
}
