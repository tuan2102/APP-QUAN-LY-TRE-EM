package com.example.quanlytreem.nativebridge

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Khởi động lại dịch vụ bảo vệ sau khi máy bật nguồn hoặc app cập nhật. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED &&
            intent.action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            return
        }
        if (ProtectionService.isActive(context)) {
            ProtectionService.start(context)
        }
    }
}
