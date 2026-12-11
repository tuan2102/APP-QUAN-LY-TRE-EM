package com.example.quanlytreem.nativebridge

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.window.OnBackInvokedDispatcher
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Màn hình khóa toàn màn hình, thân thiện với trẻ: hình minh họa (emoji), lý do,
 * nút "Xin thêm thời gian" (khi hết giờ) và "Về màn hình chính".
 * Viết bằng Kotlin thuần nên hiện được ngay cả khi app Flutter đã đóng.
 */
class LockActivity : Activity() {

    private val handler = Handler(Looper.getMainLooper())
    private var pkg: String = ""
    private var appName: String = ""
    private var kind: String = "blocked"
    private var untilMillis: Long = 0L
    private var countdownView: TextView? = null

    // Mỗi 5 giây xem còn phải khóa không (ví dụ bố mẹ vừa đồng ý cho thêm giờ, hết giờ nghỉ)
    private val recheck = object : Runnable {
        override fun run() {
            updateCountdown()
            Thread {
                val stillLocked = GuardEngine.evaluate(applicationContext, pkg) != null
                if (!stillLocked) handler.post { finish() }
            }.start()
            handler.postDelayed(this, 5_000L)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        readExtras(intent)
        // Nút Quay lại = về màn hình chính (không quay lại app đang bị khóa).
        // Android 13+ (và bắt buộc khi target Android 16) dùng OnBackInvokedCallback.
        if (Build.VERSION.SDK_INT >= 33) {
            onBackInvokedDispatcher.registerOnBackInvokedCallback(
                OnBackInvokedDispatcher.PRIORITY_DEFAULT,
            ) { goHome() }
        }
        render()
    }

    @Deprecated("Chỉ dùng cho Android 12 trở xuống")
    override fun onBackPressed() {
        goHome()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        readExtras(intent)
        render()
    }

    override fun onResume() {
        super.onResume()
        handler.removeCallbacks(recheck)
        handler.postDelayed(recheck, 1_000L)
    }

    override fun onPause() {
        handler.removeCallbacks(recheck)
        super.onPause()
    }

    private fun readExtras(intent: Intent) {
        pkg = intent.getStringExtra(EXTRA_PACKAGE).orEmpty()
        appName = intent.getStringExtra(EXTRA_APP_NAME) ?: pkg
        kind = intent.getStringExtra(EXTRA_KIND) ?: "blocked"
        untilMillis = intent.getLongExtra(EXTRA_UNTIL, 0L)
    }

    private fun render() {
        val style = styleFor(kind)
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(28), dp(56), dp(28), dp(32))
        }

        root.addView(text(style.emoji, 84f, Color.WHITE, bold = false).apply {
            gravity = Gravity.CENTER
        })
        root.addView(space(16))
        root.addView(text(style.title, 28f, Color.WHITE, bold = true))
        root.addView(space(12))
        root.addView(text(style.message, 18f, Color.WHITE, bold = false).apply { alpha = 0.95f })

        root.addView(space(16))
        root.addView(chip("Ứng dụng: $appName"))

        countdownView = text("", 20f, Color.WHITE, bold = true).apply { visibility = View.GONE }
        root.addView(space(16))
        root.addView(countdownView)
        updateCountdown()

        root.addView(space(32))
        if (kind == "daily_limit" || kind == "app_limit") {
            root.addView(button("⏰  Xin thêm thời gian", filled = true, color = style.bottom) { askForMoreTime() })
            root.addView(space(12))
        }
        root.addView(button("🏠  Về màn hình chính", filled = false, color = style.bottom) { goHome() })
        root.addView(space(24))
        root.addView(text("Bố mẹ đặt luật này để con có thời gian học, chơi và nghỉ ngơi hợp lý. ❤", 14f, Color.WHITE, false).apply {
            alpha = 0.85f
        })

        val scroll = ScrollView(this).apply {
            isFillViewport = true
            addView(root, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
        }
        // Nền màu tràn cả thanh trạng thái (Android 15+ luôn vẽ tràn viền)
        scroll.background = GradientDrawable(
            GradientDrawable.Orientation.TOP_BOTTOM,
            intArrayOf(style.top, style.bottom),
        )
        setContentView(scroll)
    }

    private fun updateCountdown() {
        val view = countdownView ?: return
        val remaining = untilMillis - System.currentTimeMillis()
        if (untilMillis <= 0L || remaining <= 0L) {
            view.visibility = View.GONE
            return
        }
        view.visibility = View.VISIBLE
        view.text = if (kind == "break") {
            val minutes = (remaining + 59_999L) / 60_000L
            "Còn khoảng $minutes phút nghỉ"
        } else {
            "Mở lại lúc ${SimpleDateFormat("HH:mm", Locale.US).format(Date(untilMillis))}"
        }
    }

    private fun askForMoreTime() {
        GuardStore.setPendingAction(
            this,
            JSONObject()
                .put("type", "extra_time")
                .put("packageName", if (kind == "app_limit") pkg else JSONObject.NULL)
                .put("appName", appName)
                .put("time", System.currentTimeMillis()),
        )
        val launch = packageManager.getLaunchIntentForPackage(packageName)
        if (launch != null) {
            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
            startActivity(launch)
        }
        finish()
    }

    private fun goHome() {
        startActivity(
            Intent(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_HOME)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        finish()
    }

    // ---------------------------------------------------------------- Giao diện
    private data class LockStyle(val emoji: String, val title: String, val message: String, val top: Int, val bottom: Int)

    private fun styleFor(kind: String): LockStyle = when (kind) {
        "sleep" -> LockStyle(
            "🌙", "Đến giờ đi ngủ rồi!",
            "Ngủ đủ giấc giúp con cao lớn và học tốt hơn. Chúc con ngủ ngon nhé!",
            Color.parseColor("#283593"), Color.parseColor("#1A237E"),
        )
        "study" -> LockStyle(
            "📚", "Đang là giờ học",
            "Bây giờ con tập trung học bài nhé. Hết giờ học con dùng lại được.",
            Color.parseColor("#2E7D32"), Color.parseColor("#1B5E20"),
        )
        "break" -> LockStyle(
            "🧘", "Nghỉ giải lao một chút nhé!",
            "Con đã dùng máy khá lâu rồi. Đứng dậy vươn vai, uống nước và cho mắt nghỉ ngơi nào.",
            Color.parseColor("#00897B"), Color.parseColor("#00695C"),
        )
        "daily_limit" -> LockStyle(
            "⏰", "Hết giờ dùng máy hôm nay rồi!",
            "Con đã dùng hết thời gian bố mẹ cho phép hôm nay. Nếu cần thêm, con hãy xin bố mẹ nhé.",
            Color.parseColor("#F57C00"), Color.parseColor("#E65100"),
        )
        "app_limit" -> LockStyle(
            "⏳", "Hết giờ dùng ứng dụng này",
            "Hôm nay con đã dùng hết thời gian cho ứng dụng này. Con có thể dùng ứng dụng khác hoặc xin thêm giờ.",
            Color.parseColor("#EF6C00"), Color.parseColor("#D84315"),
        )
        else -> LockStyle(
            "🔒", "Ứng dụng này đang bị khóa",
            "Bố mẹ chưa cho phép dùng ứng dụng này. Con hỏi bố mẹ nhé!",
            Color.parseColor("#5E35B1"), Color.parseColor("#4527A0"),
        )
    }

    private fun text(value: String, sizeSp: Float, color: Int, bold: Boolean) = TextView(this).apply {
        text = value
        setTextColor(color)
        setTextSize(TypedValue.COMPLEX_UNIT_SP, sizeSp)
        gravity = Gravity.CENTER
        if (bold) typeface = Typeface.DEFAULT_BOLD
        layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
    }

    private fun chip(value: String) = TextView(this).apply {
        text = value
        setTextColor(Color.WHITE)
        setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
        setPadding(dp(16), dp(8), dp(16), dp(8))
        background = GradientDrawable().apply {
            cornerRadius = dp(20).toFloat()
            setColor(Color.argb(60, 255, 255, 255))
        }
        layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT)
    }

    private fun button(label: String, filled: Boolean, color: Int, onClick: () -> Unit) = Button(this).apply {
        text = label
        isAllCaps = false
        setTextSize(TypedValue.COMPLEX_UNIT_SP, 18f)
        typeface = Typeface.DEFAULT_BOLD
        setTextColor(if (filled) color else Color.WHITE)
        background = GradientDrawable().apply {
            cornerRadius = dp(28).toFloat()
            if (filled) setColor(Color.WHITE) else {
                setColor(Color.TRANSPARENT)
                setStroke(dp(2), Color.WHITE)
            }
        }
        minHeight = dp(56)
        layoutParams = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(56))
        setOnClickListener { onClick() }
    }

    private fun space(heightDp: Int) = View(this).apply {
        layoutParams = LinearLayout.LayoutParams(1, dp(heightDp))
    }

    private fun dp(value: Int): Int =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value.toFloat(), resources.displayMetrics).toInt()

    companion object {
        private const val EXTRA_PACKAGE = "package"
        private const val EXTRA_APP_NAME = "app_name"
        private const val EXTRA_KIND = "kind"
        private const val EXTRA_UNTIL = "until"

        fun show(context: Context, pkg: String, appName: String, decision: LockDecision) {
            val intent = Intent(context, LockActivity::class.java)
                .putExtra(EXTRA_PACKAGE, pkg)
                .putExtra(EXTRA_APP_NAME, appName)
                .putExtra(EXTRA_KIND, decision.kind)
                .putExtra(EXTRA_UNTIL, decision.untilMillis)
                .addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP or
                        Intent.FLAG_ACTIVITY_NO_ANIMATION,
                )
            context.startActivity(intent)
        }
    }
}
