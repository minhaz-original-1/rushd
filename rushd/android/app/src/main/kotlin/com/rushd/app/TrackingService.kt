package com.rushd.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import java.util.Calendar

/**
 * ফোরগ্রাউন্ড সার্ভিস: প্রতি ৬০ সেকেন্ডে UsageStats দেখে।
 * কোনো সীমা-দেওয়া সোশ্যাল অ্যাপ আজ সীমা পার করে ফোরগ্রাউন্ডে থাকলে
 * ফুল-স্ক্রিন নোটিফিকেশন দিয়ে BreakActivity খোলে।
 * সীমা Flutter দিক থেকে SharedPreferences-এ লেখা হয় (কি: limit_<app>, মিনিট)।
 */
class TrackingService : Service() {

    companion object {
        private const val CHANNEL_ID = "rushd_tracking"
        private const val NOTIF_ID = 1001
        private const val BREAK_NOTIF_ID = 1002

        fun start(context: Context) {
            val intent = Intent(context, TrackingService::class.java)
            context.startForegroundService(intent)
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, TrackingService::class.java))
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private val checker = object : Runnable {
        override fun run() {
            checkLimits()
            handler.postDelayed(this, 60_000)
        }
    }

    override fun onCreate() {
        super.onCreate()
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID, "রুশদ ট্র্যাকিং",
                NotificationManager.IMPORTANCE_LOW
            )
        )
        startForeground(NOTIF_ID, buildTrackingNotification())
        handler.post(checker)
    }

    override fun onDestroy() {
        handler.removeCallbacks(checker)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun buildTrackingNotification(): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pi = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("রুশদ")
            .setContentText("ট্র্যাকিং চালু আছে")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pi)
            .setOngoing(true)
            .build()
    }

    private fun checkLimits() {
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        val fg = RushdAccessibilityService.lastPackage ?: return
        val limitKey = "flutter.limit_$fg"
        if (!prefs.contains(limitKey)) return
        val limit = prefs.getLong(limitKey, 0)
        if (limit <= 0) return
        val used = todayMinutes(fg)
        if (used > limit) fireBreak(fg, used, limit.toInt())
    }

    private fun todayMinutes(pkg: String): Long {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val stats = usm.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            cal.timeInMillis, System.currentTimeMillis()
        ) ?: return 0
        val hit = stats.firstOrNull { it.packageName == pkg } ?: return 0
        return hit.totalTimeInForeground / 60000
    }

    private fun fireBreak(pkg: String, used: Long, limit: Int) {
        val intent = Intent(this, BreakActivity::class.java).apply {
            putExtra("app", pkg)
            putExtra("used", used)
            putExtra("limit", limit)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        }
        val pi = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val notif = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("রুশদ")
            .setContentText("একটু বিরতি নাও")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setFullScreenIntent(pi, true)
            .setAutoCancel(true)
            .build()
        nm.notify(BREAK_NOTIF_ID, notif)
    }
}
