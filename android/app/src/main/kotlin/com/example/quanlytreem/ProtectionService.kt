package com.example.quanlytreem

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import java.util.Calendar
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit
import kotlin.math.roundToInt

/**
 * Foreground Service chạy nền trên máy trẻ, hiển thị thông báo thường trực "Đang bảo vệ con bạn"
 * và định kỳ cập nhật thời gian đã dùng hôm nay.
 */
class ProtectionService : Service() {

    private val executor = Executors.newSingleThreadScheduledExecutor()
    private var task: ScheduledFuture<*>? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        ensureChannels(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(KEY_PROTECTION_ACTIVE, false)) {
            stopSelf()
            return START_NOT_STICKY
        }

        val initialText = intent?.getStringExtra(EXTRA_CONTENT_TEXT) ?: buildTodaySummaryText()
        if (!startInForeground(buildNotification(initialText))) {
            stopSelf()
            return START_NOT_STICKY
        }

        if (task == null || task?.isCancelled == true) {
            task = executor.scheduleWithFixedDelay(
                {
                    try {
                        val text = buildTodaySummaryText()
                        getSystemService(NotificationManager::class.java)
                            ?.notify(NOTIFICATION_ID, buildNotification(text))
                    } catch (e: Exception) {
                        Log.w(TAG, "Không cập nhật được thông báo bảo vệ", e)
                    }
                },
                60,
                60,
                TimeUnit.SECONDS,
            )
        }
        return START_STICKY
    }

    override fun onDestroy() {
        task?.cancel(true)
        executor.shutdownNow()
        super.onDestroy()
    }

    private fun startInForeground(notification: Notification): Boolean = try {
        val type = if (Build.VERSION.SDK_INT >= 34) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
        } else {
            0
        }
        ServiceCompat.startForeground(this, NOTIFICATION_ID, notification, type)
        true
    } catch (e: Exception) {
        Log.w(TAG, "Không khởi chạy được ProtectionService", e)
        false
    }

    private fun buildTodaySummaryText(): String {
        if (!UsageStatsHelper.hasUsagePermission(this)) {
            return "Mở app để bật quyền xem thời gian sử dụng"
        }
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val stats = UsageStatsHelper.getUsageStats(
            this,
            cal.timeInMillis,
            System.currentTimeMillis(),
        )
        val totalMs = stats.sumOf { (it["totalTimeMs"] as? Number)?.toLong() ?: 0L }
        val minutes = (totalMs / 60_000.0).roundToInt()
        val formatted = when {
            minutes < 60 -> "$minutes phút"
            minutes % 60 == 0 -> "${minutes / 60} giờ"
            else -> "${minutes / 60} giờ ${minutes % 60} phút"
        }
        return "Hôm nay đã dùng: $formatted"
    }

    private fun buildNotification(text: String): Notification {
        val openApp = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP,
            ),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return NotificationCompat.Builder(this, CHANNEL_PROTECTION)
            .setSmallIcon(R.drawable.ic_stat_shield)
            .setContentTitle("Đang bảo vệ con bạn")
            .setContentText(text)
            .setContentIntent(openApp)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    companion object {
        private const val TAG = "ProtectionService"
        private const val NOTIFICATION_ID = 1001
        const val CHANNEL_PROTECTION = "protection"
        private const val PREFS_NAME = "quanlytreem_native"
        private const val KEY_PROTECTION_ACTIVE = "protection_active"
        private const val EXTRA_CONTENT_TEXT = "content_text"

        fun ensureChannels(context: Context) {
            val manager = context.getSystemService(NotificationManager::class.java) ?: return
            val channel = NotificationChannel(
                CHANNEL_PROTECTION,
                "Bảo vệ",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Thông báo luôn hiện khi app đang bảo vệ máy của trẻ"
                setShowBadge(false)
            }
            manager.createNotificationChannel(channel)
        }

        fun start(context: Context, contentText: String? = null) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_PROTECTION_ACTIVE, true)
                .apply()
            val intent = Intent(context, ProtectionService::class.java).apply {
                if (contentText != null) putExtra(EXTRA_CONTENT_TEXT, contentText)
            }
            try {
                ContextCompat.startForegroundService(context, intent)
            } catch (e: IllegalStateException) {
                Log.w(TAG, "Không thể bật dịch vụ nền khi app ở nền", e)
            }
        }

        fun stop(context: Context) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_PROTECTION_ACTIVE, false)
                .apply()
            context.stopService(Intent(context, ProtectionService::class.java))
        }

        fun isActive(context: Context): Boolean =
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .getBoolean(KEY_PROTECTION_ACTIVE, false)
        }
}
