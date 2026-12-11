package com.example.quanlytreem.nativebridge

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Phát hiện app đang mở (sự kiện TYPE_WINDOW_STATE_CHANGED) và mở màn hình khóa khi app bị chặn,
 * hết giờ, đang giờ ngủ/học hoặc đang nghỉ giải lao. Đọc luật từ GuardStore (SharedPreferences)
 * nên vẫn chạy khi app Flutter đã đóng.
 */
class AppGuardAccessibilityService : AccessibilityService() {

    private val handler = Handler(Looper.getMainLooper())
    private var worker: ExecutorService? = null

    /** App đang ở màn hình (bỏ qua thanh thông báo, bàn phím...). */
    @Volatile
    private var foregroundPkg: String? = null

    /** Lần cuối gửi sự kiện "cố mở app bị chặn" của từng app (tránh gửi dồn dập). */
    private val lastEventAt = HashMap<String, Long>()
    private var lastLockPkg: String? = null
    private var lastLockAt = 0L

    // App đang mở có thể hết giờ giữa chừng -> kiểm tra lại mỗi 20 giây
    private val recheck = object : Runnable {
        override fun run() {
            foregroundPkg?.let { check(it) }
            handler.postDelayed(this, RECHECK_MS)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        worker = Executors.newSingleThreadExecutor().also { executor ->
            // Dịch vụ vừa (re)start trong lúc trẻ đang mở sẵn 1 app -> tự tìm app đó để kiểm tra ngay
            executor.execute {
                val current = try {
                    UsageStatsHelper.currentForegroundPackage(applicationContext)
                } catch (e: Exception) {
                    null
                } ?: return@execute
                handler.post {
                    if (foregroundPkg == null) {
                        foregroundPkg = current
                        check(current)
                    }
                }
            }
        }
        handler.postDelayed(recheck, RECHECK_MS)
        Log.i(TAG, "Đã bật dịch vụ khóa ứng dụng")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val pkg = event.packageName?.toString() ?: return
        // Thanh thông báo/hộp thoại hệ thống hiện đè lên app: không coi là đổi app
        if (pkg == "com.android.systemui") return
        if (pkg == foregroundPkg) return
        foregroundPkg = pkg
        if (pkg == packageName) return // Màn khóa / app Quản lý trẻ em
        check(pkg)
    }

    private fun check(pkg: String) {
        if (pkg == packageName) return
        val executor = worker ?: return
        executor.execute {
            val decision = try {
                GuardEngine.evaluate(applicationContext, pkg)
            } catch (e: Exception) {
                Log.w(TAG, "Không kiểm tra được luật cho $pkg", e)
                null
            } ?: return@execute
            handler.post { showLock(pkg, decision) }
        }
    }

    private fun showLock(pkg: String, decision: LockDecision) {
        // Trẻ đã rời app đó trong lúc đang kiểm tra
        if (foregroundPkg != pkg) return
        val now = System.currentTimeMillis()
        if (pkg == lastLockPkg && now - lastLockAt < 1_500L) return
        lastLockPkg = pkg
        lastLockAt = now

        val appName = GuardEngine.appLabel(applicationContext, pkg)
        LockActivity.show(applicationContext, pkg, appName, decision)

        // Báo bố mẹ: mỗi app tối đa 1 lần / 5 phút
        if (now - (lastEventAt[pkg] ?: 0L) > EVENT_THROTTLE_MS) {
            lastEventAt[pkg] = now
            GuardStore.addEvent(applicationContext, "blocked_app", pkg, appName, decision.kind)
        }
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        worker?.shutdownNow()
        worker = null
        super.onDestroy()
    }

    companion object {
        private const val TAG = "AppGuard"
        private const val RECHECK_MS = 20_000L
        private const val EVENT_THROTTLE_MS = 5 * 60_000L

        /** Dịch vụ đã được bật trong Cài đặt > Hỗ trợ tiếp cận chưa. */
        fun isEnabled(context: Context): Boolean {
            val enabled = Settings.Secure.getString(
                context.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
            ) ?: return false
            val full = "${context.packageName}/${AppGuardAccessibilityService::class.java.name}"
            val short = "${context.packageName}/.${AppGuardAccessibilityService::class.java.simpleName}"
            return enabled.split(':').any { it.equals(full, true) || it.equals(short, true) }
        }
    }
}
