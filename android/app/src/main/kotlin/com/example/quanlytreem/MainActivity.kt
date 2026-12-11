package com.example.quanlytreem

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ProtectionService.ensureChannels(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, USAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasUsagePermission" -> {
                        result.success(UsageStatsHelper.hasUsagePermission(this))
                    }
                    "openUsageSettings" -> {
                        UsageStatsHelper.openUsageSettings(this)
                        result.success(null)
                    }
                    "getUsageStats" -> {
                        val start = (call.argument<Number>("start"))?.toLong() ?: 0L
                        val end = (call.argument<Number>("end"))?.toLong() ?: System.currentTimeMillis()
                        result.success(UsageStatsHelper.getUsageStats(this, start, end))
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PROTECTION_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasNotificationPermission" -> {
                        result.success(UsageStatsHelper.hasNotificationPermission(this))
                    }
                    "isIgnoringBatteryOptimizations" -> {
                        result.success(UsageStatsHelper.isIgnoringBatteryOptimizations(this))
                    }
                    "openBatteryOptimizationSettings" -> {
                        UsageStatsHelper.openBatteryOptimizationSettings(this)
                        result.success(null)
                    }
                    "openNotificationSettings" -> {
                        UsageStatsHelper.openNotificationSettings(this)
                        result.success(null)
                    }
                    "startProtectionService" -> {
                        val summary = call.argument<String>("summary")
                        ProtectionService.start(this, summary)
                        result.success(null)
                    }
                    "stopProtectionService" -> {
                        ProtectionService.stop(this)
                        result.success(null)
                    }
                    "androidSdkInt" -> {
                        result.success(Build.VERSION.SDK_INT)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private companion object {
        const val USAGE_CHANNEL = "quanlytreem/usage"
        const val PROTECTION_CHANNEL = "quanlytreem/protection"
    }
}
