import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'local_notifications.g.dart';

/// Kênh thông báo của phần Dart (nhắc nhở theo giờ do Kotlin gửi, xem ProtectionService).
abstract final class NotificationChannels {
  /// Yêu cầu xin thêm giờ, kết quả, cảnh báo cho bố mẹ.
  static const family = 'family';

  /// Bước 12: nhắc ngồi xa màn hình / đi ngủ.
  static const eyeCare = 'eye_care';
}

/// Thông báo cục bộ (flutter_local_notifications): dùng cho thông báo Dart chủ động gửi, kể cả
/// từ tác vụ nền của workmanager.
class LocalNotifications {
  LocalNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<bool>? _init;

  /// Bấm vào thông báo: payload, ví dụ `requests:{childId}`.
  final _taps = StreamController<String>.broadcast();

  Stream<String> get taps => _taps.stream;

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  Future<bool> _ensureInit() => _init ??= _initialize();

  Future<bool> _initialize() async {
    if (!isSupported) return false;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat_shield')),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) _taps.add(payload);
        },
      );
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          NotificationChannels.family,
          'Gia đình',
          description: 'Yêu cầu xin thêm giờ, kết quả và cảnh báo từ máy của con',
          importance: Importance.high,
        ),
      );
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          NotificationChannels.eyeCare,
          'Bảo vệ mắt',
          description: 'Nhắc ngồi xa màn hình và đi ngủ',
          importance: Importance.high,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Chưa khởi tạo được thông báo: $e');
      return false;
    }
  }

  /// Payload của thông báo đã mở app (app đang tắt, bấm thông báo để mở).
  Future<String?> launchPayload() async {
    if (!await _ensureInit()) return null;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      return details?.notificationResponse?.payload;
    } catch (_) {
      return null;
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String channel = NotificationChannels.family,
    String? payload,
  }) async {
    if (!await _ensureInit()) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel,
            channel == NotificationChannels.eyeCare ? 'Bảo vệ mắt' : 'Gia đình',
            importance: Importance.high,
            priority: Priority.high,
            styleInformation: BigTextStyleInformation(body),
            icon: 'ic_stat_shield',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Không hiện được thông báo: $e');
    }
  }

  /// Id thông báo ổn định từ một chuỗi (ví dụ id yêu cầu) để không bị trùng / hiện 2 lần.
  static int idFor(String key) => 0x3000 + (key.hashCode & 0x0FFFFFFF);
}

@Riverpod(keepAlive: true)
LocalNotifications localNotifications(Ref ref) => LocalNotifications();
