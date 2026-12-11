package com.example.quanlytreem.nativebridge

import android.Manifest
import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat

data class AppUsageStat(
    val packageName: String,
    val appName: String,
    val category: String,
    val totalTimeMs: Long,
)

object UsageStatsHelper {
    private const val SETTINGS_PACKAGE = "com.android.settings"
    private const val LOOKBACK_MILLIS = 2 * 60 * 60 * 1000L

    fun hasUsagePermission(context: Context): Boolean {
        val appOps = context.getSystemService(AppOpsManager::class.java) ?: return false
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            context.packageName,
        )
        return if (mode == AppOpsManager.MODE_DEFAULT) {
            context.checkSelfPermission(Manifest.permission.PACKAGE_USAGE_STATS) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            mode == AppOpsManager.MODE_ALLOWED
        }
    }

    fun hasNotificationPermission(context: Context): Boolean =
        NotificationManagerCompat.from(context).areNotificationsEnabled()

    fun isIgnoringBatteryOptimizations(context: Context): Boolean =
        context.getSystemService(PowerManager::class.java)
            ?.isIgnoringBatteryOptimizations(context.packageName) == true

    fun openUsageSettings(context: Context) {
        val direct = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
            if (Build.VERSION.SDK_INT >= 29) {
                data = Uri.fromParts("package", context.packageName, null)
            }
        }
        startFirstAvailable(context, direct, Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
    }

    fun openBatteryOptimizationSettings(context: Context) {
        @Suppress("BatteryLife")
        val direct = Intent(
            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
            Uri.parse("package:${context.packageName}"),
        )
        startFirstAvailable(
            context,
            direct,
            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
        )
    }

    fun openNotificationSettings(context: Context) {
        val direct = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
            .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
        val fallback = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.parse("package:${context.packageName}"),
        )
        startFirstAvailable(context, direct, fallback)
    }

    private fun startFirstAvailable(context: Context, vararg intents: Intent) {
        for (intent in intents) {
            try {
                context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return
            } catch (_: ActivityNotFoundException) {
            } catch (_: SecurityException) {
            }
        }
    }

    fun getUsageStats(context: Context, startMs: Long, endMs: Long): List<Map<String, Any>> {
        if (!hasUsagePermission(context) || endMs <= startMs) return emptyList()

        val usageStatsManager = context.getSystemService(UsageStatsManager::class.java) ?: return emptyList()
        val pm = context.packageManager
        val ignored = ignoredPackagesFor(context)

        val events = usageStatsManager.queryEvents(startMs - LOOKBACK_MILLIS, endMs)
            ?: return emptyList()

        val totals = HashMap<String, Long>()
        var currentPkg: String? = null
        // Màn hình (activity) đang hiện của app đó: 1 app có thể chuyển qua nhiều màn hình
        var currentClass: String? = null
        var currentStart = 0L

        fun closeCurrent(at: Long) {
            val pkg = currentPkg ?: return
            val start = maxOf(currentStart, startMs)
            val end = minOf(at, endMs)
            if (end > start && pkg !in ignored) {
                totals[pkg] = (totals[pkg] ?: 0L) + (end - start)
            }
            currentPkg = null
            currentClass = null
        }

        val event = UsageEvents.Event()
        val screenOff = if (Build.VERSION.SDK_INT >= 28) UsageEvents.Event.SCREEN_NON_INTERACTIVE else -1
        val keyguardShown = if (Build.VERSION.SDK_INT >= 28) UsageEvents.Event.KEYGUARD_SHOWN else -1
        val deviceShutdown = if (Build.VERSION.SDK_INT >= 29) UsageEvents.Event.DEVICE_SHUTDOWN else -1

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.timeStamp > endMs) break
            when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> {
                    val pkg = event.packageName.orEmpty()
                    if (pkg != currentPkg) {
                        closeCurrent(event.timeStamp)
                        currentPkg = pkg
                        currentStart = event.timeStamp
                    }
                    currentClass = event.className
                }
                // Chỉ dừng đếm khi chính màn hình đang hiện bị tạm dừng. Không dùng ACTIVITY_STOPPED:
                // màn hình cũ của cùng app (vd. Chrome chuyển sang màn chào) dừng SAU KHI màn mới đã
                // hiện, nếu tính sẽ cắt mất thời gian đang dùng.
                UsageEvents.Event.ACTIVITY_PAUSED -> {
                    if (event.packageName == currentPkg && event.className == currentClass) {
                        closeCurrent(event.timeStamp)
                    }
                }
                screenOff, keyguardShown, deviceShutdown -> closeCurrent(event.timeStamp)
            }
        }
        closeCurrent(endMs)

        return totals.entries
            .filter { it.value > 0L }
            .sortedByDescending { it.value }
            .map { (pkg, totalMs) ->
                val info = resolveAppInfo(pm, pkg)
                mapOf(
                    "packageName" to info.packageName,
                    "appName" to info.appName,
                    "category" to info.category,
                    "totalTimeMs" to totalMs,
                )
            }
    }

    /**
     * App đang hiện trên màn hình theo UsageStats (null nếu không rõ hoặc chưa có quyền).
     * Dùng khi dịch vụ khóa vừa khởi động lại (cập nhật app, khởi động máy): app đang mở sẵn
     * chưa phát sự kiện đổi cửa sổ nên dịch vụ chưa biết để kiểm tra.
     */
    fun currentForegroundPackage(context: Context, lookbackMs: Long = 60 * 60_000L): String? {
        if (!hasUsagePermission(context)) return null
        val usm = context.getSystemService(UsageStatsManager::class.java) ?: return null
        val now = System.currentTimeMillis()
        val events = usm.queryEvents(now - lookbackMs, now) ?: return null
        val event = UsageEvents.Event()
        var pkg: String? = null
        var cls: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> {
                    pkg = event.packageName
                    cls = event.className
                }
                UsageEvents.Event.ACTIVITY_PAUSED -> if (event.packageName == pkg && event.className == cls) {
                    pkg = null
                    cls = null
                }
            }
        }
        return pkg
    }

    /** Không tính giờ dùng: chính app này, màn hình chính (launcher), giao diện hệ thống. */
    fun ignoredPackagesFor(context: Context): Set<String> = buildSet {
        val pm = context.packageManager
        add(context.packageName)
        add("android")
        add("com.android.systemui")
        val homeIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val launchers = if (Build.VERSION.SDK_INT >= 33) {
            pm.queryIntentActivities(
                homeIntent,
                PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(homeIntent, PackageManager.MATCH_DEFAULT_ONLY)
        }
        launchers
            .map { it.activityInfo.packageName }
            .filterNot { it == SETTINGS_PACKAGE }
            .forEach { add(it) }
    }

    private fun resolveAppInfo(pm: PackageManager, packageName: String): AppUsageStat {
        return try {
            val info = if (Build.VERSION.SDK_INT >= 33) {
                pm.getApplicationInfo(packageName, PackageManager.ApplicationInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                pm.getApplicationInfo(packageName, 0)
            }
            val label = info.loadLabel(pm).toString()
            AppUsageStat(
                packageName = packageName,
                appName = label,
                category = AppCategorizer.categorize(info, label),
                totalTimeMs = 0L,
            )
        } catch (_: PackageManager.NameNotFoundException) {
            AppUsageStat(
                packageName = packageName,
                appName = packageName,
                category = "other",
                totalTimeMs = 0L,
            )
        }
    }
}
