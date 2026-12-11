package com.example.quanlytreem

import io.flutter.embedding.android.FlutterActivity

/**
 * Màn hình Flutter chính.
 *
 * Các MethodChannel native ("quanlytreem/usage", "quanlytreem/protection") nằm trong plugin
 * packages/quanlytreem_native, được Flutter tự đăng ký cho mọi FlutterEngine -> dùng được
 * cả khi app đang mở lẫn trong tác vụ nền của workmanager.
 */
class MainActivity : FlutterActivity()
