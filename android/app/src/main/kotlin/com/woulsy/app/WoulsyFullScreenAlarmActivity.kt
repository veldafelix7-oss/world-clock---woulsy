package com.woulsy.app

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class WoulsyFullScreenAlarmActivity : Activity() {
    private var alarmId = -1
    private var snoozeMinutes = 10

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        alarmId = intent.getIntExtra(WoulsyAlarmScheduler.EXTRA_ID, -1)
        snoozeMinutes = intent.getIntExtra("snooze_minutes", 10)
        buildAlarmScreen()
    }

    private fun buildAlarmScreen() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(28), dp(36), dp(28), dp(36))
            background = GradientDrawable(GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(20, 28, 42), Color.rgb(41, 62, 92), Color.rgb(18, 23, 33)))
        }
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(28), dp(36), dp(28), dp(36))
            background = GradientDrawable().apply {
                setColor(0x2BFFFFFF)
                setCornerRadius(dp(34).toFloat())
                setStroke(dp(1), 0x70FFFFFF)
            }
        }
        val title = TextView(this).apply {
            text = "Woulsy Alarm"
            textSize = 16f
            letterSpacing = .18f
            setTextColor(Color.rgb(211, 224, 245))
            gravity = Gravity.CENTER
        }
        val time = TextView(this).apply {
            text = intent.getStringExtra("alarm_time") ?: "--:--"
            textSize = 62f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, dp(20), 0, dp(10))
        }
        val label = TextView(this).apply {
            text = intent.getStringExtra("alarm_label").orEmpty().ifBlank { "Alarm berbunyi" }
            textSize = 19f
            setTextColor(Color.rgb(230, 236, 247))
            gravity = Gravity.CENTER
        }
        val actions = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            setPadding(0, dp(30), 0, 0)
        }
        val snooze = Button(this).apply {
            text = "Tunda ${snoozeMinutes} mnt"
            setTextColor(Color.WHITE)
            background = GradientDrawable().apply { setColor(0xFF5379C9.toInt()); setCornerRadius(dp(28).toFloat()) }
            setOnClickListener { finishWithAction(WoulsyAlarmScheduler.SNOOZE_ACTION) }
        }
        val dismiss = Button(this).apply {
            text = "Matikan"
            setTextColor(Color.rgb(35, 43, 56))
            background = GradientDrawable().apply { setColor(0xFFE7ECF5.toInt()); setCornerRadius(dp(28).toFloat()) }
            setOnClickListener { finishWithAction(WoulsyAlarmScheduler.DISMISS_ACTION) }
        }
        actions.addView(snooze, LinearLayout.LayoutParams(0, dp(54), 1f).apply { marginEnd = dp(8) })
        actions.addView(dismiss, LinearLayout.LayoutParams(0, dp(54), 1f).apply { marginStart = dp(8) })
        card.addView(title)
        card.addView(time)
        card.addView(label)
        card.addView(actions)
        root.addView(card, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT))
        setContentView(root)
    }

    private fun finishWithAction(action: String) {
        if (alarmId >= 0) {
            val request = Intent(this, WoulsyAlarmReceiver::class.java).apply {
                putExtra(WoulsyAlarmScheduler.EXTRA_ID, alarmId)
                putExtra(WoulsyAlarmScheduler.EXTRA_ACTION, action)
            }
            sendBroadcast(request)
        }
        finish()
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()
}
