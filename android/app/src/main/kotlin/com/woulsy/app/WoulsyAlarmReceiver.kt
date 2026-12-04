package com.woulsy.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class WoulsyAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        WoulsyAlarmScheduler.onAlarmBroadcast(context, intent)
    }
}

class WoulsyAlarmBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED || intent.action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            intent.action == "android.intent.action.QUICKBOOT_POWERON" || intent.action == "com.htc.intent.action.QUICKBOOT_POWERON") {
            WoulsyAlarmScheduler.restoreAfterBoot(context)
        }
    }
}
