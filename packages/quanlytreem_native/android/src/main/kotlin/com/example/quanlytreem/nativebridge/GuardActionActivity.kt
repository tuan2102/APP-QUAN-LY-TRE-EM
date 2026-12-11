package com.example.quanlytreem.nativebridge

import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Bundle
import org.json.JSONObject

/**
 * Activity trong suốt, không giao diện: bấm thông báo (ví dụ nhắc nghỉ mắt 20-20-20) thì ghi lại
 * "việc cần làm" cho Dart rồi mở app. Dart đọc bằng takePendingAction khi app hiện lên.
 */
class GuardActionActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        intent.getStringExtra(EXTRA_ACTION)?.let { raw ->
            try {
                val action = JSONObject(raw).put("time", System.currentTimeMillis())
                GuardStore.setPendingAction(this, action)
            } catch (_: Exception) {
            }
        }
        packageManager.getLaunchIntentForPackage(packageName)?.let {
            it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
            startActivity(it)
        }
        finish()
    }

    companion object {
        private const val EXTRA_ACTION = "action"

        fun pendingIntent(context: Context, requestCode: Int, action: JSONObject): PendingIntent {
            val intent = Intent(context, GuardActionActivity::class.java)
                .putExtra(EXTRA_ACTION, action.toString())
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
        }
    }
}
