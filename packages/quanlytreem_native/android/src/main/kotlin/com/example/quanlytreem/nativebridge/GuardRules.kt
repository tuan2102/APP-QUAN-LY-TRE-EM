package com.example.quanlytreem.nativebridge

import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/** Khung giờ ngủ/học. days: 1 = Thứ Hai ... 7 = Chủ nhật (giống DateTime.weekday của Dart). */
data class ScheduleRule(val type: String, val days: Set<Int>, val start: Int, val end: Int) {
    private val crossesMidnight get() = end <= start

    fun contains(cal: Calendar): Boolean {
        val minute = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val today = isoWeekday(cal)
        if (!crossesMidnight) return today in days && minute >= start && minute < end
        val yesterday = if (today == 1) 7 else today - 1
        return (today in days && minute >= start) || (yesterday in days && minute < end)
    }

    /** Thời điểm kết thúc (ms) của khung giờ đang diễn ra. */
    fun endMillis(cal: Calendar): Long {
        val minute = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val endCal = (cal.clone() as Calendar).apply {
            if (crossesMidnight && minute >= start) add(Calendar.DAY_OF_MONTH, 1)
            set(Calendar.HOUR_OF_DAY, end / 60)
            set(Calendar.MINUTE, end % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        return endCal.timeInMillis
    }

    /** Lần bắt đầu kế tiếp sau [cal] (ms), null nếu không có ngày nào. */
    fun nextStartMillis(cal: Calendar): Long? {
        for (offset in 0..7) {
            val day = (cal.clone() as Calendar).apply {
                add(Calendar.DAY_OF_MONTH, offset)
                set(Calendar.HOUR_OF_DAY, start / 60)
                set(Calendar.MINUTE, start % 60)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            if (isoWeekday(day) in days && day.timeInMillis > cal.timeInMillis) return day.timeInMillis
        }
        return null
    }

    companion object {
        /** Calendar: Chủ nhật = 1 ... Thứ Bảy = 7  ->  ISO: Thứ Hai = 1 ... Chủ nhật = 7. */
        fun isoWeekday(cal: Calendar): Int = ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7) + 1
    }
}

/** Luật riêng của một app. status: allowed | blocked | pending. */
data class AppRule(
    val status: String,
    val alwaysAllowed: Boolean,
    val limitMinutes: Int,
    val name: String?,
)

/**
 * Bộ luật gọn do Dart ghi xuống (kênh "quanlytreem/guard", method saveSnapshot).
 * Lưu trong SharedPreferences để AccessibilityService vẫn chạy khi app Flutter đã đóng.
 */
data class GuardSnapshot(
    val childName: String,
    val weekdayLimit: Int,
    val weekendLimit: Int,
    val schedules: List<ScheduleRule>,
    val breakEnabled: Boolean,
    val breakAfter: Int,
    val breakMinutes: Int,
    val eyeRest: Boolean,
    val bedtimeReminder: Boolean,
    val lockNewApps: Boolean,
    val apps: Map<String, AppRule>,
    val grantDate: String,
    val grantTotal: Int,
    val grantPerApp: Map<String, Int>,
) {
    fun limitFor(cal: Calendar): Int {
        val weekday = ScheduleRule.isoWeekday(cal)
        return if (weekday >= 6) weekendLimit else weekdayLimit
    }

    fun activeSchedule(cal: Calendar): ScheduleRule? =
        schedules.firstOrNull { it.type == "sleep" && it.contains(cal) }
            ?: schedules.firstOrNull { it.contains(cal) }

    fun extraTotal(today: String): Int = if (grantDate == today) grantTotal else 0

    fun extraFor(pkg: String, today: String): Int = if (grantDate == today) grantPerApp[pkg] ?: 0 else 0

    fun appName(pkg: String): String? = apps[pkg]?.name

    companion object {
        fun parse(json: String?): GuardSnapshot? {
            if (json.isNullOrBlank()) return null
            return try {
                val o = JSONObject(json)
                val schedules = mutableListOf<ScheduleRule>()
                val rawSchedules = o.optJSONArray("schedules") ?: JSONArray()
                for (i in 0 until rawSchedules.length()) {
                    val s = rawSchedules.optJSONObject(i) ?: continue
                    val days = mutableSetOf<Int>()
                    val rawDays = s.optJSONArray("days") ?: JSONArray()
                    for (d in 0 until rawDays.length()) days.add(rawDays.optInt(d))
                    schedules.add(
                        ScheduleRule(
                            type = s.optString("type", "sleep"),
                            days = days,
                            start = s.optInt("start"),
                            end = s.optInt("end"),
                        ),
                    )
                }
                val apps = mutableMapOf<String, AppRule>()
                val rawApps = o.optJSONObject("apps") ?: JSONObject()
                for (pkg in rawApps.keys()) {
                    val a = rawApps.optJSONObject(pkg) ?: continue
                    apps[pkg] = AppRule(
                        status = a.optString("s", "allowed"),
                        alwaysAllowed = a.optBoolean("a", false),
                        limitMinutes = a.optInt("l", 0),
                        name = a.optString("n").takeIf { it.isNotEmpty() },
                    )
                }
                val grants = o.optJSONObject("grants") ?: JSONObject()
                val perApp = mutableMapOf<String, Int>()
                val rawPerApp = grants.optJSONObject("perApp") ?: JSONObject()
                for (pkg in rawPerApp.keys()) perApp[pkg] = rawPerApp.optInt(pkg)

                GuardSnapshot(
                    childName = o.optString("childName"),
                    weekdayLimit = o.optInt("weekdayLimit", 0),
                    weekendLimit = o.optInt("weekendLimit", 0),
                    schedules = schedules,
                    breakEnabled = o.optBoolean("breakEnabled", false),
                    breakAfter = o.optInt("breakAfter", 45),
                    breakMinutes = o.optInt("breakMinutes", 10),
                    eyeRest = o.optBoolean("eyeRest", false),
                    bedtimeReminder = o.optBoolean("bedtimeReminder", false),
                    lockNewApps = o.optBoolean("lockNewApps", false),
                    apps = apps,
                    grantDate = grants.optString("date"),
                    grantTotal = grants.optInt("total", 0),
                    grantPerApp = perApp,
                )
            } catch (e: Exception) {
                null
            }
        }
    }
}

/** Lý do khóa. kind: blocked | sleep | study | break | daily_limit | app_limit */
data class LockDecision(val kind: String, val untilMillis: Long = 0L)
