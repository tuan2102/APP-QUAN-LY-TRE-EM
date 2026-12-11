package com.example.quanlytreem.nativebridge

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.os.Build
import java.io.ByteArrayOutputStream
import java.util.Calendar

/** Tự phân loại app vào 5 nhóm: study | entertainment | game | social | other. */
object AppCategorizer {
    private val studyWords = listOf(
        "edu", "learn", "school", "study", "math", "toán", "học", "english", "tiếng anh",
        "dictionary", "từ điển", "duolingo", "khan", "quizlet", "classroom", "olm", "vnedu",
        "hocmai", "monkey", "elsa", "photomath", "brainly", "lingo", "teach", "science", "kids academy",
    )
    private val socialWords = listOf(
        "facebook", "messenger", "zalo", "tiktok", "musically", "instagram", "twitter", "threads",
        "snapchat", "discord", "telegram", "whatsapp", "viber", "reddit", "pinterest", "wechat",
    )
    private val gameWords = listOf(
        "game", "roblox", "minecraft", "mojang", "pubg", "freefire", "garena", "supercell",
        "liên quân", "candy", "puzzle", "racing",
    )
    private val entertainmentWords = listOf(
        "youtube", "netflix", "spotify", "music", "video", "tv", "movie", "phim", "mp3",
        "nhaccuatui", "fptplay", "vieon", "comic", "truyện", "anime", "podcast", "camera", "gallery", "photos",
    )

    fun categorize(info: ApplicationInfo, label: String): String {
        @Suppress("DEPRECATION")
        val isGame = (info.flags and ApplicationInfo.FLAG_IS_GAME) != 0
        val declared = info.category
        val text = "${label.lowercase()} ${info.packageName.lowercase()}"
        fun has(words: List<String>) = words.any { text.contains(it) }
        return when {
            declared == ApplicationInfo.CATEGORY_GAME || isGame -> "game"
            declared == ApplicationInfo.CATEGORY_SOCIAL -> "social"
            declared == ApplicationInfo.CATEGORY_VIDEO ||
                declared == ApplicationInfo.CATEGORY_AUDIO ||
                declared == ApplicationInfo.CATEGORY_IMAGE ||
                declared == ApplicationInfo.CATEGORY_NEWS -> "entertainment"
            has(studyWords) -> "study"
            has(socialWords) -> "social"
            has(gameWords) -> "game"
            has(entertainmentWords) -> "entertainment"
            declared == ApplicationInfo.CATEGORY_PRODUCTIVITY -> "study"
            else -> "other"
        }
    }
}

/** Danh sách app đã cài (có icon launcher) và lịch sử mở app theo giờ. */
object InstalledAppsHelper {
    private const val ICON_SIZE_PX = 72

    /**
     * List<Map{packageName: String, appName: String, category: String, installedAt: Long ms, icon: ByteArray PNG}>
     */
    fun getInstalledApps(context: Context): List<Map<String, Any?>> {
        val pm = context.packageManager
        val launcherIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val activities = if (Build.VERSION.SDK_INT >= 33) {
            pm.queryIntentActivities(launcherIntent, PackageManager.ResolveInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(launcherIntent, 0)
        }
        val packages = activities.map { it.activityInfo.packageName }.toSet() - context.packageName
        return packages.mapNotNull { pkg -> describe(context, pkg) }.sortedBy { (it["appName"] as String).lowercase() }
    }

    fun describe(context: Context, pkg: String): Map<String, Any?>? {
        val pm = context.packageManager
        return try {
            val info = if (Build.VERSION.SDK_INT >= 33) {
                pm.getApplicationInfo(pkg, PackageManager.ApplicationInfoFlags.of(0L))
            } else {
                @Suppress("DEPRECATION")
                pm.getApplicationInfo(pkg, 0)
            }
            val packageInfo = if (Build.VERSION.SDK_INT >= 33) {
                pm.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0L))
            } else {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(pkg, 0)
            }
            val label = info.loadLabel(pm).toString()
            mapOf(
                "packageName" to pkg,
                "appName" to label,
                "category" to AppCategorizer.categorize(info, label),
                "installedAt" to packageInfo.firstInstallTime,
                "icon" to iconPng(info.loadIcon(pm)),
            )
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    /** Icon thu nhỏ 72x72 dạng PNG (vài KB) để gửi lên Firestore. */
    private fun iconPng(drawable: Drawable): ByteArray? = try {
        val bitmap = Bitmap.createBitmap(ICON_SIZE_PX, ICON_SIZE_PX, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, ICON_SIZE_PX, ICON_SIZE_PX)
        drawable.draw(canvas)
        ByteArrayOutputStream().use { out ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
            bitmap.recycle()
            out.toByteArray()
        }
    } catch (_: Exception) {
        null
    }

    /**
     * Số lần mở từng app theo giờ trong [startMs, endMs):
     * List<Map{packageName: String, hour: Int (0-23), count: Int}>.
     * Một "lần mở" = chuyển sang app đó từ app khác/màn hình chính.
     */
    fun getAppOpens(context: Context, startMs: Long, endMs: Long): List<Map<String, Any>> {
        if (!UsageStatsHelper.hasUsagePermission(context) || endMs <= startMs) return emptyList()
        val usm = context.getSystemService(UsageStatsManager::class.java) ?: return emptyList()
        val events = usm.queryEvents(startMs, endMs) ?: return emptyList()
        val ignored = UsageStatsHelper.ignoredPackagesFor(context)
        val counts = HashMap<Pair<String, Int>, Int>()
        val cal = Calendar.getInstance()
        val event = UsageEvents.Event()
        var lastPkg: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType != UsageEvents.Event.ACTIVITY_RESUMED) continue
            val pkg = event.packageName ?: continue
            if (pkg == lastPkg) continue
            lastPkg = pkg
            if (pkg in ignored) continue
            cal.timeInMillis = event.timeStamp
            val key = pkg to cal.get(Calendar.HOUR_OF_DAY)
            counts[key] = (counts[key] ?: 0) + 1
        }
        return counts.map { (key, count) ->
            mapOf("packageName" to key.first, "hour" to key.second, "count" to count)
        }
    }
}
