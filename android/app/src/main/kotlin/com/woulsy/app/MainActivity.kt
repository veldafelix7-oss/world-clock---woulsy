package com.woulsy.app

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var waitingForSettings: String? = null
    private val notificationRequestCode = 8031

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "woulsy/timezone")
            .setMethodCallHandler { call, result ->
                if (call.method == "getLocalTimeZone") result.success(TimeZone.getDefault().id)
                else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "woulsy/alarm")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "requestPermissions" -> requestAlarmPermissions(result)
                        "schedule" -> {
                            val args = call.arguments as Map<*, *>
                            WoulsyAlarmScheduler.schedule(this, args)
                            result.success(null)
                        }
                        "cancel" -> {
                            val id = (call.argument<Number>("id") ?: error("Missing alarm id")).toInt()
                            WoulsyAlarmScheduler.cancel(this, id)
                            result.success(null)
                        }
                        "cancelAll" -> {
                            WoulsyAlarmScheduler.cancelAll(this)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) {
                    result.error("woulsy_alarm_error", error.message ?: "Alarm operation failed", null)
                }
            }
    }

    private fun requestAlarmPermissions(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= 33 && ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            pendingPermissionResult = result
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), notificationRequestCode)
            return
        }
        requestExactAlarmPermission(result)
    }

    private fun requestExactAlarmPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(AlarmManager::class.java)
            if (!manager.canScheduleExactAlarms()) {
                pendingPermissionResult = result
                waitingForSettings = "exact"
                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName"))
                try {
                    startActivity(intent)
                } catch (error: Exception) {
                    waitingForSettings = null
                    pendingPermissionResult = null
                    result.error("exact_alarm_settings_unavailable", error.message, null)
                }
                return
            }
        }
        requestFullScreenIntentPermission(result)
    }

    private fun requestFullScreenIntentPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= 34 && !getSystemService(NotificationManager::class.java).canUseFullScreenIntent()) {
            pendingPermissionResult = result
            waitingForSettings = "full_screen"
            try {
                startActivity(Intent("android.settings.MANAGE_APP_USE_FULL_SCREEN_INTENT", Uri.parse("package:$packageName")))
            } catch (_: Exception) {
                waitingForSettings = null
                pendingPermissionResult = null
                result.success(true) // Normal lock-screen notification actions remain available.
            }
            return
        }
        result.success(true)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != notificationRequestCode) return
        val result = pendingPermissionResult ?: return
        pendingPermissionResult = null
        if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
            requestExactAlarmPermission(result)
        } else {
            result.success(false)
        }
    }

    override fun onResume() {
        super.onResume()
        when (waitingForSettings) {
            "exact" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                waitingForSettings = null
                val result = pendingPermissionResult
                pendingPermissionResult = null
                if (getSystemService(AlarmManager::class.java).canScheduleExactAlarms()) {
                    if (result != null) requestFullScreenIntentPermission(result)
                } else result?.success(false)
            }
            "full_screen" -> {
                waitingForSettings = null
                val result = pendingPermissionResult
                pendingPermissionResult = null
                // Full-screen access is optional; notifications and lock-screen actions still work.
                result?.success(true)
            }
        }
    }
}
