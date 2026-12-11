package com.example.quanlytreem.nativebridge

import android.content.Context
import android.content.SharedPreferences
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.CopyOnWriteArrayList

/**
 * Trạng thái dùng chung giữa AccessibilityService, ProtectionService, LockActivity và Dart.
 * Lưu trong SharedPreferences "quanlytreem_guard" để còn nguyên khi app Flutter bị đóng.
 */
object GuardStore {
    private const val PREFS = "quanlytreem_guard"
    private const val KEY_SNAPSHOT = "snapshot"
    private const val KEY_EVENTS = "events"
    private const val KEY_NEXT_EVENT_ID = "next_event_id"
    private const val KEY_PENDING_ACTION = "pending_action"
    private const val KEY_LOCAL_PENDING = "local_pending_packages"
    private const val KEY_BREAK_UNTIL = "break_until"
    private const val KEY_REMINDED = "reminded_keys"
    private const val MAX_EVENTS = 200

    @Volatile
    private var cachedJson: String? = null

    @Volatile
    private var cachedSnapshot: GuardSnapshot? = null

    /** Các EventSink của kênh "quanlytreem/guard_events" (mỗi FlutterEngine một sink). */
    val sinks = CopyOnWriteArrayList<EventChannel.EventSink>()
    private val mainHandler = Handler(Looper.getMainLooper())

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    // ------------------------------------------------------------------ Bộ luật
    fun saveSnapshot(context: Context, json: String): Boolean {
        val parsed = GuardSnapshot.parse(json) ?: return false
        prefs(context).edit().putString(KEY_SNAPSHOT, json).apply()
        cachedJson = json
        cachedSnapshot = parsed
        // App bố mẹ đã duyệt thì bỏ khỏi danh sách chờ duyệt cục bộ
        val approved = parsed.apps.filterValues { it.status == "allowed" || it.alwaysAllowed }.keys
        if (approved.isNotEmpty()) removeLocalPending(context, approved)
        return true
    }

    fun snapshot(context: Context): GuardSnapshot? {
        val json = prefs(context).getString(KEY_SNAPSHOT, null)
        if (json != cachedJson) {
            cachedJson = json
            cachedSnapshot = GuardSnapshot.parse(json)
        }
        return cachedSnapshot
    }

    fun clearAll(context: Context) {
        prefs(context).edit().clear().apply()
        cachedJson = null
        cachedSnapshot = null
    }

    // ------------------------------------------------------------------ App mới chờ duyệt (cục bộ)
    fun localPending(context: Context): Set<String> =
        prefs(context).getStringSet(KEY_LOCAL_PENDING, emptySet()) ?: emptySet()

    fun addLocalPending(context: Context, pkg: String) {
        val next = localPending(context).toMutableSet().apply { add(pkg) }
        prefs(context).edit().putStringSet(KEY_LOCAL_PENDING, next).apply()
    }

    private fun removeLocalPending(context: Context, packages: Set<String>) {
        val current = localPending(context)
        if (current.none { it in packages }) return
        prefs(context).edit().putStringSet(KEY_LOCAL_PENDING, current - packages).apply()
    }

    // ------------------------------------------------------------------ Nghỉ giải lao bắt buộc
    fun breakUntil(context: Context): Long = prefs(context).getLong(KEY_BREAK_UNTIL, 0L)

    fun setBreakUntil(context: Context, until: Long) {
        prefs(context).edit().putLong(KEY_BREAK_UNTIL, until).apply()
    }

    // ------------------------------------------------------------------ Nhắc nhở đã gửi (mỗi mốc 1 lần)
    /** Trả về true nếu [key] chưa từng nhắc (và đánh dấu đã nhắc). Chỉ giữ các mốc của hôm nay/hôm qua. */
    fun markReminded(context: Context, key: String, today: String): Boolean {
        val current = prefs(context).getStringSet(KEY_REMINDED, emptySet()) ?: emptySet()
        if (key in current) return false
        val kept = current.filter { it.contains(today) }.toMutableSet().apply { add(key) }
        prefs(context).edit().putStringSet(KEY_REMINDED, kept).apply()
        return true
    }

    // ------------------------------------------------------------------ Sự kiện gửi lên Dart
    /**
     * Ghi sự kiện (cố mở app bị chặn, cài app mới...) vào hàng đợi; Dart đọc bằng peekEvents và
     * xác nhận bằng ackEvents sau khi đã gửi lên Firestore. Đồng thời báo ngay qua EventChannel.
     */
    @Synchronized
    fun addEvent(context: Context, type: String, pkg: String, appName: String?, reason: String?) {
        val p = prefs(context)
        val id = p.getLong(KEY_NEXT_EVENT_ID, 1L)
        val event = JSONObject()
            .put("id", id)
            .put("type", type)
            .put("packageName", pkg)
            .put("appName", appName ?: pkg)
            .put("reason", reason ?: "")
            .put("time", System.currentTimeMillis())
        val events = JSONArray(p.getString(KEY_EVENTS, "[]"))
        events.put(event)
        val trimmed = JSONArray()
        val from = maxOf(0, events.length() - MAX_EVENTS)
        for (i in from until events.length()) trimmed.put(events.get(i))
        p.edit()
            .putString(KEY_EVENTS, trimmed.toString())
            .putLong(KEY_NEXT_EVENT_ID, id + 1)
            .apply()

        val payload = jsonToMap(event)
        mainHandler.post { sinks.forEach { it.success(payload) } }
    }

    @Synchronized
    fun peekEvents(context: Context): List<Map<String, Any?>> {
        val events = JSONArray(prefs(context).getString(KEY_EVENTS, "[]"))
        return (0 until events.length()).mapNotNull { events.optJSONObject(it)?.let(::jsonToMap) }
    }

    @Synchronized
    fun ackEvents(context: Context, upToId: Long) {
        val events = JSONArray(prefs(context).getString(KEY_EVENTS, "[]"))
        val kept = JSONArray()
        for (i in 0 until events.length()) {
            val e = events.optJSONObject(i) ?: continue
            if (e.optLong("id") > upToId) kept.put(e)
        }
        prefs(context).edit().putString(KEY_EVENTS, kept.toString()).apply()
    }

    // ------------------------------------------------------------------ Việc cần làm khi mở app
    /** Ví dụ trẻ bấm "Xin thêm thời gian" trên màn khóa -> Dart mở màn xin thêm giờ. */
    fun setPendingAction(context: Context, action: JSONObject) {
        prefs(context).edit().putString(KEY_PENDING_ACTION, action.toString()).apply()
    }

    fun takePendingAction(context: Context): Map<String, Any?>? {
        val raw = prefs(context).getString(KEY_PENDING_ACTION, null) ?: return null
        prefs(context).edit().remove(KEY_PENDING_ACTION).apply()
        return try {
            val action = JSONObject(raw)
            // Việc quá 10 phút thì bỏ (trẻ đã không bấm vào)
            if (System.currentTimeMillis() - action.optLong("time") > 10 * 60_000L) null else jsonToMap(action)
        } catch (_: Exception) {
            null
        }
    }

    private fun jsonToMap(o: JSONObject): Map<String, Any?> {
        val map = HashMap<String, Any?>()
        for (key in o.keys()) {
            map[key] = when (val v = o.get(key)) {
                JSONObject.NULL -> null
                else -> v
            }
        }
        return map
    }
}
