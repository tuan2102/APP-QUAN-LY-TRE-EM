package com.example.quanlytreem.nativebridge

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Đăng ký 2 MethodChannel cho MỌI FlutterEngine (app đang mở và engine chạy nền của workmanager).
 *
 * Kênh "quanlytreem/usage":
 * - hasUsagePermission() -> Boolean
 * - openUsageSettings() -> null
 * - getUsageStats(start: Long ms, end: Long ms) ->
 *   List<Map{packageName: String, appName: String, category: String, totalTimeMs: Long}>
 *
 * Kênh "quanlytreem/protection":
 * - hasNotificationPermission() -> Boolean
 * - openNotificationSettings() -> null
 * - isIgnoringBatteryOptimizations() -> Boolean
 * - openBatteryOptimizationSettings() -> null
 * - startProtectionService(summary: String?) -> null
 * - stopProtectionService() -> null
 * - isProtectionActive() -> Boolean
 * - androidSdkInt() -> Int
 *
 * Kênh "quanlytreem/guard" (Bước 7, 9, 10, 11):
 * - saveSnapshot(json: String) -> Boolean   (bộ luật gọn cho AccessibilityService, xem GuardSnapshot)
 * - clearGuard() -> null                    (gỡ liên kết: xóa luật, sự kiện)
 * - isAccessibilityEnabled() -> Boolean, openAccessibilitySettings() -> null
 * - canDrawOverlays() -> Boolean, openOverlaySettings() -> null
 * - getInstalledApps() -> List<Map{packageName, appName, category, installedAt: Long, icon: ByteArray?}>
 * - getAppOpens(start: Long, end: Long) -> List<Map{packageName, hour: Int, count: Int}>
 * - peekEvents() -> List<Map{id: Long, type, packageName, appName, reason, time: Long}>
 * - ackEvents(upToId: Long) -> null
 * - takePendingAction() -> Map{type: "extra_time"|"eye_rest", packageName?, appName?}?
 * - getGuardStatus() -> Map{breakUntil: Long, manufacturer: String}
 *
 * EventChannel "quanlytreem/guard_events": phát Map sự kiện (cố mở app bị chặn, cài app mới)
 * ngay khi xảy ra, cùng dạng với peekEvents.
 *
 * Kênh "quanlytreem/sensors" (Bảo vệ mắt - Nhóm 1, không cần quyền):
 * - readEnvironment(timeoutMs: Int) ->
 *   Map{lux: Double?, gravityX: Double?, gravityY: Double?, gravityZ: Double?}
 */
class QuanlytreemNativePlugin : FlutterPlugin {

    private var usageChannel: MethodChannel? = null
    private var protectionChannel: MethodChannel? = null
    private var guardChannel: MethodChannel? = null
    private var guardEvents: EventChannel? = null
    private var sensorsChannel: MethodChannel? = null
    private var guardSink: EventChannel.EventSink? = null
    private var context: Context? = null

    // Đọc UsageEvents có thể mất vài trăm ms -> làm ở luồng riêng, không chặn giao diện
    private var worker: ExecutorService? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val appContext = binding.applicationContext
        context = appContext
        worker = Executors.newSingleThreadExecutor()
        ProtectionService.ensureChannels(appContext)

        usageChannel = MethodChannel(binding.binaryMessenger, USAGE_CHANNEL).apply {
            setMethodCallHandler { call, result -> onUsageCall(appContext, call, result) }
        }
        protectionChannel = MethodChannel(binding.binaryMessenger, PROTECTION_CHANNEL).apply {
            setMethodCallHandler { call, result -> onProtectionCall(appContext, call, result) }
        }
        guardChannel = MethodChannel(binding.binaryMessenger, GUARD_CHANNEL).apply {
            setMethodCallHandler { call, result -> onGuardCall(appContext, call, result) }
        }
        sensorsChannel = MethodChannel(binding.binaryMessenger, SENSORS_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "readEnvironment" -> {
                        val timeout = (call.argument<Number>("timeoutMs")?.toLong() ?: 600L).coerceIn(100L, 3000L)
                        EnvironmentSensors.read(appContext, timeout) { result.success(it) }
                    }
                    else -> result.notImplemented()
                }
            }
        }
        guardEvents = EventChannel(binding.binaryMessenger, GUARD_EVENTS_CHANNEL).apply {
            setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                        guardSink?.let { GuardStore.sinks.remove(it) }
                        guardSink = events
                        GuardStore.sinks.add(events)
                    }

                    override fun onCancel(arguments: Any?) {
                        guardSink?.let { GuardStore.sinks.remove(it) }
                        guardSink = null
                    }
                },
            )
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        usageChannel?.setMethodCallHandler(null)
        protectionChannel?.setMethodCallHandler(null)
        guardChannel?.setMethodCallHandler(null)
        sensorsChannel?.setMethodCallHandler(null)
        sensorsChannel = null
        guardEvents?.setStreamHandler(null)
        guardSink?.let { GuardStore.sinks.remove(it) }
        guardSink = null
        usageChannel = null
        protectionChannel = null
        guardChannel = null
        guardEvents = null
        worker?.shutdown()
        worker = null
        context = null
    }

    private fun onUsageCall(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasUsagePermission" -> result.success(UsageStatsHelper.hasUsagePermission(context))
            "openUsageSettings" -> {
                UsageStatsHelper.openUsageSettings(context)
                result.success(null)
            }
            "getUsageStats" -> {
                val start = call.argument<Number>("start")?.toLong() ?: 0L
                val end = call.argument<Number>("end")?.toLong() ?: System.currentTimeMillis()
                runInBackground(result) { UsageStatsHelper.getUsageStats(context, start, end) }
            }
            else -> result.notImplemented()
        }
    }

    private fun onProtectionCall(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasNotificationPermission" ->
                result.success(UsageStatsHelper.hasNotificationPermission(context))
            "openNotificationSettings" -> {
                UsageStatsHelper.openNotificationSettings(context)
                result.success(null)
            }
            "isIgnoringBatteryOptimizations" ->
                result.success(UsageStatsHelper.isIgnoringBatteryOptimizations(context))
            "openBatteryOptimizationSettings" -> {
                UsageStatsHelper.openBatteryOptimizationSettings(context)
                result.success(null)
            }
            "startProtectionService" -> {
                ProtectionService.start(context, call.argument<String>("summary"))
                result.success(null)
            }
            "stopProtectionService" -> {
                ProtectionService.stop(context)
                result.success(null)
            }
            "isProtectionActive" -> result.success(ProtectionService.isActive(context))
            "androidSdkInt" -> result.success(Build.VERSION.SDK_INT)
            else -> result.notImplemented()
        }
    }

    private fun onGuardCall(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "saveSnapshot" -> {
                val json = call.argument<String>("json").orEmpty()
                result.success(GuardStore.saveSnapshot(context, json))
            }
            "clearGuard" -> {
                GuardStore.clearAll(context)
                result.success(null)
            }
            "isAccessibilityEnabled" -> result.success(AppGuardAccessibilityService.isEnabled(context))
            "openAccessibilitySettings" -> {
                openSettings(context, Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                result.success(null)
            }
            "canDrawOverlays" -> result.success(Settings.canDrawOverlays(context))
            "openOverlaySettings" -> {
                openSettings(
                    context,
                    Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:" + context.packageName)),
                    Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION),
                )
                result.success(null)
            }
            "getInstalledApps" -> runInBackground(result) { InstalledAppsHelper.getInstalledApps(context) }
            "getAppOpens" -> {
                val start = call.argument<Number>("start")?.toLong() ?: 0L
                val end = call.argument<Number>("end")?.toLong() ?: System.currentTimeMillis()
                runInBackground(result) { InstalledAppsHelper.getAppOpens(context, start, end) }
            }
            "peekEvents" -> result.success(GuardStore.peekEvents(context))
            "ackEvents" -> {
                GuardStore.ackEvents(context, call.argument<Number>("upToId")?.toLong() ?: 0L)
                result.success(null)
            }
            "takePendingAction" -> result.success(GuardStore.takePendingAction(context))
            "getGuardStatus" -> result.success(
                mapOf(
                    "breakUntil" to GuardStore.breakUntil(context),
                    "manufacturer" to Build.MANUFACTURER.orEmpty(),
                ),
            )
            else -> result.notImplemented()
        }
    }

    private fun openSettings(context: Context, vararg intents: Intent) {
        for (intent in intents) {
            try {
                context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return
            } catch (_: ActivityNotFoundException) {
            } catch (_: SecurityException) {
            }
        }
    }

    private fun runInBackground(result: MethodChannel.Result, block: () -> Any?) {
        val executor = worker
        if (executor == null || executor.isShutdown) {
            result.error("detached", "Plugin đã tách khỏi FlutterEngine", null)
            return
        }
        executor.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (e: Exception) {
                Log.w(TAG, "Lỗi đọc dữ liệu sử dụng", e)
                mainHandler.post { result.error("usage_error", e.message, null) }
            }
        }
    }

    private companion object {
        const val TAG = "QuanlytreemNative"
        const val USAGE_CHANNEL = "quanlytreem/usage"
        const val PROTECTION_CHANNEL = "quanlytreem/protection"
        const val GUARD_CHANNEL = "quanlytreem/guard"
        const val GUARD_EVENTS_CHANNEL = "quanlytreem/guard_events"
        const val SENSORS_CHANNEL = "quanlytreem/sensors"
    }
}
