package com.example.quanlytreem.nativebridge

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.telecom.TelecomManager
import android.view.inputmethod.InputMethodManager
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/** Thời gian đã dùng hôm nay (đọc từ UsageStats, có cache ngắn để không đọc liên tục). */
data class TodayUsage(val totalMs: Long, val perAppMs: Map<String, Long>)

/**
 * Bộ não khóa ứng dụng: quyết định app [pkg] có được mở lúc này không, theo bộ luật Dart ghi xuống.
 * Chạy hoàn toàn bằng Kotlin nên vẫn hoạt động khi app Flutter đã đóng.
 */
object GuardEngine {
    private const val USAGE_CACHE_MS = 15_000L

    @Volatile
    private var cachedUsage: TodayUsage? = null

    @Volatile
    private var cachedUsageAt = 0L

    @Volatile
    private var exemptCache: Set<String>? = null

    @Volatile
    private var exemptCacheAt = 0L

    fun todayKey(cal: Calendar = Calendar.getInstance()): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(cal.time)

    fun startOfToday(): Long = Calendar.getInstance().apply {
        set(Calendar.HOUR_OF_DAY, 0)
        set(Calendar.MINUTE, 0)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
    }.timeInMillis

    @Synchronized
    fun todayUsage(context: Context, maxAgeMs: Long = USAGE_CACHE_MS): TodayUsage {
        val now = System.currentTimeMillis()
        val cached = cachedUsage
        if (cached != null && now - cachedUsageAt < maxAgeMs) return cached
        val stats = UsageStatsHelper.getUsageStats(context, startOfToday(), now)
        val perApp = HashMap<String, Long>()
        for (item in stats) {
            val pkg = item["packageName"] as? String ?: continue
            perApp[pkg] = (item["totalTimeMs"] as? Number)?.toLong() ?: 0L
        }
        val usage = TodayUsage(perApp.values.sum(), perApp)
        cachedUsage = usage
        cachedUsageAt = now
        return usage
    }

    /** null = được dùng; khác null = phải khóa, kèm lý do. */
    fun evaluate(context: Context, pkg: String, now: Calendar = Calendar.getInstance()): LockDecision? {
        if (isExempt(context, pkg)) return null
        val snapshot = GuardStore.snapshot(context) ?: return null
        val rule = snapshot.apps[pkg]
        if (rule?.alwaysAllowed == true) return null

        // 1. App bị chặn hoặc app mới đang chờ bố mẹ duyệt
        val locallyPending = pkg in GuardStore.localPending(context) && rule?.status != "allowed"
        if (rule?.status == "blocked" || rule?.status == "pending" || locallyPending) {
            return LockDecision("blocked")
        }

        // 2. Giờ ngủ / giờ học
        snapshot.activeSchedule(now)?.let { return LockDecision(it.type, it.endMillis(now)) }

        // 3. Đang nghỉ giải lao bắt buộc
        val breakUntil = GuardStore.breakUntil(context)
        if (breakUntil > now.timeInMillis) return LockDecision("break", breakUntil)

        // 4. Giới hạn tổng / giới hạn riêng của app
        val today = todayKey(now)
        val limit = snapshot.limitFor(now)
        val appLimit = rule?.limitMinutes ?: 0
        if (limit <= 0 && appLimit <= 0) return null
        val usage = todayUsage(context)
        if (limit > 0) {
            val allowedMs = (limit + snapshot.extraTotal(today)) * 60_000L
            if (usage.totalMs >= allowedMs) return LockDecision("daily_limit")
        }
        if (appLimit > 0) {
            val allowedMs = (appLimit + snapshot.extraFor(pkg, today)) * 60_000L
            if ((usage.perAppMs[pkg] ?: 0L) >= allowedMs) return LockDecision("app_limit")
        }
        return null
    }

    /** App không bao giờ khóa: chính app này, màn hình chính, gọi điện, bàn phím, Cài đặt, hệ thống. */
    fun isExempt(context: Context, pkg: String): Boolean {
        val now = System.currentTimeMillis()
        val cached = exemptCache
        val exempt = if (cached != null && now - exemptCacheAt < 60_000L) {
            cached
        } else {
            buildExempt(context).also {
                exemptCache = it
                exemptCacheAt = now
            }
        }
        return pkg in exempt
    }

    private fun buildExempt(context: Context): Set<String> = buildSet {
        val pm = context.packageManager
        add(context.packageName)
        addAll(
            listOf(
                "android",
                "com.android.systemui",
                "com.android.settings",
                "com.android.emergency",
                "com.android.phone",
                "com.android.server.telecom",
                "com.android.permissioncontroller",
                "com.google.android.permissioncontroller",
                "com.android.packageinstaller",
                "com.google.android.packageinstaller",
            ),
        )
        // Màn hình chính (launcher)
        val home = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val launchers = if (Build.VERSION.SDK_INT >= 33) {
            pm.queryIntentActivities(home, PackageManager.ResolveInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(home, 0)
        }
        launchers.forEach { add(it.activityInfo.packageName) }
        // Ứng dụng gọi điện mặc định (luôn gọi được cho bố mẹ / cấp cứu)
        try {
            context.getSystemService(TelecomManager::class.java)?.defaultDialerPackage?.let { add(it) }
        } catch (_: SecurityException) {
        }
        // Bàn phím
        context.getSystemService(InputMethodManager::class.java)
            ?.enabledInputMethodList
            ?.forEach { add(it.packageName) }
    }

    fun appLabel(context: Context, pkg: String): String {
        GuardStore.snapshot(context)?.appName(pkg)?.let { return it }
        return try {
            val pm = context.packageManager
            val info = if (Build.VERSION.SDK_INT >= 33) {
                pm.getApplicationInfo(pkg, PackageManager.ApplicationInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                pm.getApplicationInfo(pkg, 0)
            }
            info.loadLabel(pm).toString()
        } catch (_: Exception) {
            pkg
        }
    }
}
