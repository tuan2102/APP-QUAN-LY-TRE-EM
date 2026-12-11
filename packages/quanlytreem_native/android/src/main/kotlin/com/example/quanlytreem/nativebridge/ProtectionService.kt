package com.example.quanlytreem.nativebridge

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject
import java.util.Calendar
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit
import kotlin.math.roundToInt

/**
 * Foreground Service chạy nền trên máy trẻ, hiển thị thông báo thường trực "Đang bảo vệ con bạn".
 *
 * Mỗi 30 giây:
 * - Cập nhật thời gian đã dùng hôm nay trên thông báo thường trực.
 * - Nhắc khi còn 10 và 5 phút (giới hạn tổng và giới hạn từng app) - Bước 7.
 * - Nhắc trước giờ ngủ 15 phút, cảnh báo dùng liên tục + bắt nghỉ, nhắc 20-20-20 - Bước 11.
 * Theo dõi bật/tắt màn hình để tính thời gian dùng liên tục, và phát hiện app mới cài - Bước 10.
 *
 * Nhắc nhở làm bằng Kotlin (không dùng flutter_local_notifications) vì phải chạy đúng giờ cả khi
 * trẻ đang ở app khác và app Flutter đã bị đóng.
 */
class ProtectionService : Service() {

    private val executor = Executors.newSingleThreadScheduledExecutor()
    private var task: ScheduledFuture<*>? = null
    private var tickCount = 0

    // ----- Thời gian dùng máy liên tục (theo màn hình bật/tắt)
    @Volatile private var screenOn = true
    @Volatile private var continuousSince = System.currentTimeMillis()
    @Volatile private var screenOffAt = 0L
    @Volatile private var lastEyeRestAt = System.currentTimeMillis()

    /** Phút đã dùng từng app ở lần kiểm tra trước (biết app nào đang được dùng). */
    private val lastAppMs = HashMap<String, Long>()

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val now = System.currentTimeMillis()
            when (intent.action) {
                Intent.ACTION_SCREEN_OFF -> {
                    screenOn = false
                    screenOffAt = now
                }
                Intent.ACTION_SCREEN_ON, Intent.ACTION_USER_PRESENT -> {
                    if (screenOn) return
                    screenOn = true
                    val offFor = now - screenOffAt
                    val snapshot = GuardStore.snapshot(context)
                    // Tắt màn hình đủ lâu = đã nghỉ -> tính lại thời gian dùng liên tục
                    val restMs = (snapshot?.breakMinutes ?: 5).coerceAtLeast(1) * 60_000L
                    if (offFor >= restMs) continuousSince = now
                    if (offFor >= 60_000L) lastEyeRestAt = now
                }
            }
        }
    }

    private val packageReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val pkg = intent.data?.schemeSpecificPart ?: return
            when (intent.action) {
                Intent.ACTION_PACKAGE_ADDED -> {
                    if (intent.getBooleanExtra(Intent.EXTRA_REPLACING, false)) return
                    val name = GuardEngine.appLabel(context, pkg)
                    // Bật "Khóa app mới đến khi duyệt" -> khóa ngay trên máy, kể cả khi đang mất mạng
                    if (GuardStore.snapshot(context)?.lockNewApps == true) {
                        GuardStore.addLocalPending(context, pkg)
                    }
                    GuardStore.addEvent(context, "new_app", pkg, name, null)
                }
                Intent.ACTION_PACKAGE_FULLY_REMOVED ->
                    GuardStore.addEvent(context, "app_removed", pkg, pkg, null)
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        ensureChannels(this)
        screenOn = getSystemService(PowerManager::class.java)?.isInteractive ?: true
        ContextCompat.registerReceiver(
            this,
            screenReceiver,
            IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_USER_PRESENT)
            },
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        // Android 8+ không gửi PACKAGE_ADDED cho receiver khai báo trong Manifest -> đăng ký ở đây
        ContextCompat.registerReceiver(
            this,
            packageReceiver,
            IntentFilter().apply {
                addAction(Intent.ACTION_PACKAGE_ADDED)
                addAction(Intent.ACTION_PACKAGE_FULLY_REMOVED)
                addDataScheme("package")
            },
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!isActive(this)) {
            stopSelf()
            return START_NOT_STICKY
        }

        val initialText = intent?.getStringExtra(EXTRA_CONTENT_TEXT) ?: "Đang khởi động..."
        if (!startInForeground(buildNotification(initialText))) {
            stopSelf()
            return START_NOT_STICKY
        }

        if (task == null || task?.isCancelled == true) {
            task = executor.scheduleWithFixedDelay(::tick, 0, TICK_SECONDS, TimeUnit.SECONDS)
        }
        return START_STICKY
    }

    override fun onDestroy() {
        task?.cancel(true)
        executor.shutdownNow()
        try {
            unregisterReceiver(screenReceiver)
            unregisterReceiver(packageReceiver)
        } catch (_: IllegalArgumentException) {
        }
        super.onDestroy()
    }

    private fun tick() {
        try {
            val hasUsage = UsageStatsHelper.hasUsagePermission(this)
            val usage = if (hasUsage) GuardEngine.todayUsage(this, maxAgeMs = 20_000L) else null
            // Thông báo thường trực: mỗi phút cập nhật 1 lần
            if (tickCount++ % 2 == 0) {
                val text = if (usage == null) {
                    "Mở app để bật quyền xem thời gian sử dụng"
                } else {
                    "Hôm nay đã dùng: ${formatMinutes((usage.totalMs / 60_000.0).roundToInt())}"
                }
                getSystemService(NotificationManager::class.java)?.notify(NOTIFICATION_ID, buildNotification(text))
            }
            val snapshot = GuardStore.snapshot(this) ?: return
            if (screenOn) checkReminders(snapshot, usage)
        } catch (e: Exception) {
            Log.w(TAG, "Lỗi khi kiểm tra nhắc nhở", e)
        }
    }

    private fun checkReminders(snapshot: GuardSnapshot, usage: TodayUsage?) {
        val now = System.currentTimeMillis()
        val cal = Calendar.getInstance()
        val today = GuardEngine.todayKey(cal)

        // --- Bước 7: còn 10 / 5 phút (giới hạn tổng)
        val limit = snapshot.limitFor(cal)
        if (usage != null && limit > 0) {
            val allowedMinutes = limit + snapshot.extraTotal(today)
            val remainingMs = allowedMinutes * 60_000L - usage.totalMs
            remindLeft(remainingMs, "total_${today}_$allowedMinutes", null)
        }

        // --- Bước 7: còn 10 / 5 phút (giới hạn riêng từng app, chỉ nhắc app đang được dùng)
        if (usage != null) {
            for ((pkg, rule) in snapshot.apps) {
                if (rule.limitMinutes <= 0 || rule.alwaysAllowed) continue
                val used = usage.perAppMs[pkg] ?: 0L
                val previous = lastAppMs.put(pkg, used)
                if (previous == null || used <= previous) continue
                val allowedMinutes = rule.limitMinutes + snapshot.extraFor(pkg, today)
                remindLeft(allowedMinutes * 60_000L - used, "app_${pkg}_${today}_$allowedMinutes", rule.name ?: pkg)
            }
        }

        // --- Bước 11: nhắc trước giờ ngủ 15 phút
        if (snapshot.bedtimeReminder) {
            for (s in snapshot.schedules.filter { it.type == "sleep" }) {
                val start = s.nextStartMillis(cal) ?: continue
                val minutesLeft = (start - now) / 60_000.0
                if (minutesLeft in 0.0..15.0 && GuardStore.markReminded(this, "bed_${start}_$today", today)) {
                    notifyReminder(
                        ID_BEDTIME,
                        "🌙 Sắp đến giờ ngủ",
                        "Còn khoảng ${minutesLeft.roundToInt().coerceAtLeast(1)} phút nữa là đến giờ ngủ. Con chuẩn bị cất máy nhé!",
                    )
                }
            }
        }

        // --- Bước 11: dùng liên tục X phút -> bắt nghỉ Y phút
        val breakUntil = GuardStore.breakUntil(this)
        if (snapshot.breakEnabled && breakUntil <= now) {
            if (breakUntil > 0 && continuousSince < breakUntil) continuousSince = breakUntil
            val usedMinutes = (now - continuousSince) / 60_000.0
            if (usedMinutes >= snapshot.breakAfter) {
                val until = now + snapshot.breakMinutes * 60_000L
                GuardStore.setBreakUntil(this, until)
                continuousSince = until
                notifyReminder(
                    ID_BREAK,
                    "🧘 Nghỉ giải lao ${snapshot.breakMinutes} phút",
                    "Con đã dùng máy ${snapshot.breakAfter} phút liên tục. Đứng dậy vươn vai, uống nước và cho mắt nghỉ nhé!",
                )
            } else if (usedMinutes >= snapshot.breakAfter - 2 &&
                GuardStore.markReminded(this, "breakwarn_${continuousSince}_$today", today)
            ) {
                notifyReminder(
                    ID_BREAK,
                    "Sắp đến giờ nghỉ giải lao",
                    "Khoảng 2 phút nữa con nghỉ giải lao ${snapshot.breakMinutes} phút nhé.",
                )
            }
        }

        // --- Bước 11: 20-20-20 (mỗi 20 phút nhìn xa 6 m trong 20 giây)
        if (snapshot.eyeRest && now - maxOf(lastEyeRestAt, continuousSince) >= EYE_REST_INTERVAL_MS) {
            lastEyeRestAt = now
            notifyReminder(
                ID_EYE_REST,
                "👀 Nghỉ mắt 20 giây nào!",
                "Con nhìn ra xa khoảng 6 mét trong 20 giây nhé. Bấm vào đây để đếm ngược cùng nhau.",
                action = JSONObject().put("type", "eye_rest").put("time", now),
            )
        }
    }

    private fun remindLeft(remainingMs: Long, key: String, appName: String?) {
        val today = GuardEngine.todayKey()
        val minutes = when {
            remainingMs <= 0 -> return
            remainingMs <= 5 * 60_000L -> 5
            remainingMs <= 10 * 60_000L -> 10
            else -> return
        }
        if (!GuardStore.markReminded(this, "left${minutes}_$key", today)) return
        // Đã nhắc mốc 5 phút thì không nhắc lại mốc 10 phút
        GuardStore.markReminded(this, "left10_$key", today)
        val title = if (appName == null) "⏰ Còn $minutes phút dùng máy" else "⏳ Còn $minutes phút dùng $appName"
        val text = if (appName == null) {
            "Hôm nay con còn khoảng $minutes phút. Con chuẩn bị dừng lại nhé!"
        } else {
            "Hôm nay con còn khoảng $minutes phút cho $appName."
        }
        notifyReminder(if (appName == null) ID_TIME_LEFT else ID_APP_LEFT, title, text)
    }

    private fun notifyReminder(id: Int, title: String, text: String, action: JSONObject? = null) {
        val contentIntent = if (action != null) {
            GuardActionActivity.pendingIntent(this, id, action)
        } else {
            launchAppIntent(id)
        }
        val notification = NotificationCompat.Builder(this, CHANNEL_REMINDERS)
            .setSmallIcon(R.drawable.ic_stat_shield)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setContentIntent(contentIntent)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .build()
        try {
            getSystemService(NotificationManager::class.java)?.notify(id, notification)
        } catch (e: SecurityException) {
            Log.w(TAG, "Chưa có quyền gửi thông báo", e)
        }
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

    private fun launchAppIntent(requestCode: Int): PendingIntent {
        // Bấm thông báo -> mở app (lấy màn hình chính của app, plugin không biết tên MainActivity)
        val launchIntent = (packageManager.getLaunchIntentForPackage(packageName) ?: Intent())
            .setPackage(packageName)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(
            this,
            requestCode,
            launchIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    private fun buildNotification(text: String): Notification =
        NotificationCompat.Builder(this, CHANNEL_PROTECTION)
            .setSmallIcon(R.drawable.ic_stat_shield)
            .setContentTitle("Đang bảo vệ con bạn")
            .setContentText(text)
            .setContentIntent(launchAppIntent(0))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()

    private fun formatMinutes(minutes: Int): String = when {
        minutes < 60 -> "$minutes phút"
        minutes % 60 == 0 -> "${minutes / 60} giờ"
        else -> "${minutes / 60} giờ ${minutes % 60} phút"
    }

    companion object {
        private const val TAG = "ProtectionService"
        private const val NOTIFICATION_ID = 1001
        private const val ID_TIME_LEFT = 2001
        private const val ID_APP_LEFT = 2002
        private const val ID_BEDTIME = 2003
        private const val ID_BREAK = 2004
        private const val ID_EYE_REST = 2005
        private const val TICK_SECONDS = 30L
        private const val EYE_REST_INTERVAL_MS = 20 * 60_000L

        const val CHANNEL_PROTECTION = "protection"
        const val CHANNEL_REMINDERS = "reminders"
        private const val PREFS_NAME = "quanlytreem_native"
        private const val KEY_PROTECTION_ACTIVE = "protection_active"
        private const val EXTRA_CONTENT_TEXT = "content_text"

        fun ensureChannels(context: Context) {
            val manager = context.getSystemService(NotificationManager::class.java) ?: return
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_PROTECTION, "Bảo vệ", NotificationManager.IMPORTANCE_LOW).apply {
                    description = "Thông báo luôn hiện khi app đang bảo vệ máy của trẻ"
                    setShowBadge(false)
                },
            )
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_REMINDERS, "Nhắc nhở", NotificationManager.IMPORTANCE_HIGH).apply {
                    description = "Nhắc sắp hết giờ, giờ ngủ, nghỉ giải lao, nghỉ mắt 20-20-20"
                },
            )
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
