import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/notifications/local_notifications.dart';
import '../../../core/storage/preferences_provider.dart';
import '../../devices/data/device_link_repository.dart';
import '../../guard/presentation/guard_providers.dart';
import '../../usage/data/usage_repository.dart';
import '../data/face_sampler.dart';
import '../domain/eye_guard_logic.dart';

part 'eye_guard_providers.g.dart';

/// Kiểm tra mỗi 45 giây khi trẻ đang mở app (trong khoảng 30-60 giây đề bài yêu cầu).
const eyeCheckInterval = Duration(seconds: 45);

/// Khi nghi quá gần: đo dày hơn để xác nhận "liên tục 10 giây".
const eyeCloseCheckInterval = Duration(seconds: 2);

enum EyeReminderKind { tooClose, sleepy }

class EyeGuardStatus {
  const EyeGuardStatus({
    this.enabledByParent = false,
    this.calibrated = false,
    this.cameraActive = false,
    this.lastDistanceCm,
    this.lastReminder,
    this.reminderCount = 0,
    this.problem,
  });

  /// Bố mẹ bật "Bảo vệ mắt bằng camera".
  final bool enabledByParent;

  /// Đã đo mốc 30 cm.
  final bool calibrated;

  /// Camera đang bật (hiện biểu tượng cho trẻ biết).
  final bool cameraActive;
  final double? lastDistanceCm;
  final EyeReminderKind? lastReminder;

  /// Tăng mỗi lần nhắc (giao diện dựa vào đây để hiện hộp thoại).
  final int reminderCount;

  /// Vì sao chưa chạy (chưa cấp quyền camera...).
  final String? problem;

  bool get running => enabledByParent && calibrated && problem == null;

  EyeGuardStatus copyWith({
    bool? cameraActive,
    double? lastDistanceCm,
    bool clearDistance = false,
    EyeReminderKind? lastReminder,
    int? reminderCount,
    String? problem,
    bool clearProblem = false,
  }) => EyeGuardStatus(
    enabledByParent: enabledByParent,
    calibrated: calibrated,
    cameraActive: cameraActive ?? this.cameraActive,
    lastDistanceCm: clearDistance ? null : (lastDistanceCm ?? this.lastDistanceCm),
    lastReminder: lastReminder ?? this.lastReminder,
    reminderCount: reminderCount ?? this.reminderCount,
    problem: clearProblem ? null : (problem ?? this.problem),
  );
}

/// Bước 12 - Bảo vệ mắt: chỉ chạy khi app đang mở trên màn hình (package camera không chạy nền).
/// Mỗi lần đo: mở camera trước, lấy 1 khung hình, ML Kit tìm khuôn mặt NGAY TRÊN MÁY, đóng camera.
/// Không lưu, không gửi ảnh; chỉ đếm số lần nhắc để bố mẹ xem trong thống kê.
@Riverpod(keepAlive: true)
class EyeGuard extends _$EyeGuard {
  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  EyeGuardTracker? _tracker;
  bool _resumed = true;

  @override
  EyeGuardStatus build() {
    final linked = ref.watch(linkedChildProvider.select((v) => v.value != null));
    final enabled = ref.watch(
      childGuardStateProvider.select((v) => v.value?.rules.faceDistanceCheck ?? false),
    );
    final ratio = ref.watch(sharedPreferencesProvider).getDouble(PrefKeys.faceCalibrationRatio);

    ref.onDispose(_stop);
    final status = EyeGuardStatus(enabledByParent: linked && enabled, calibrated: ratio != null);
    if (!status.enabledByParent || ratio == null) return status;

    _tracker = EyeGuardTracker(calibrationRatio: ratio);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _resumed = true;
        _schedule(const Duration(seconds: 5));
      },
      onPause: () {
        _resumed = false;
        _timer?.cancel();
      },
    );
    _schedule(const Duration(seconds: 5));
    return status;
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    if (!_resumed) return;
    _timer = Timer(delay, () => unawaited(_check()));
  }

  Future<void> _check() async {
    final tracker = _tracker;
    if (tracker == null || !_resumed) return;
    final sampler = ref.read(faceSamplerProvider);
    state = state.copyWith(cameraActive: true);
    final result = await sampler.sample();
    if (!ref.mounted) return;
    state = state.copyWith(cameraActive: false);

    if (result.error == SampleError.permissionDenied) {
      state = state.copyWith(problem: 'Chưa cho phép dùng camera');
      return; // Không đo nữa cho tới khi cấp quyền (mở lại màn thiết lập)
    }
    if (result.error != null) {
      _schedule(eyeCheckInterval);
      return;
    }

    final verdict = tracker.add(result.sample, DateTime.now());
    state = state.copyWith(
      lastDistanceCm: tracker.lastDistanceCm,
      clearDistance: tracker.lastDistanceCm == null,
      clearProblem: true,
    );
    switch (verdict) {
      case EyeGuardVerdict.checkCloser:
        _schedule(eyeCloseCheckInterval);
      case EyeGuardVerdict.remindTooClose:
        await _remind(EyeReminderKind.tooClose);
        _schedule(eyeCheckInterval);
      case EyeGuardVerdict.remindSleepy:
        await _remind(EyeReminderKind.sleepy);
        _schedule(eyeCheckInterval);
      case EyeGuardVerdict.ok:
        _schedule(eyeCheckInterval);
    }
  }

  Future<void> _remind(EyeReminderKind kind) async {
    state = state.copyWith(lastReminder: kind, reminderCount: state.reminderCount + 1);
    final tooClose = kind == EyeReminderKind.tooClose;
    unawaited(ref.read(usageRepositoryProvider).recordEyeWarning(tooClose: tooClose));
    await ref.read(localNotificationsProvider).show(
      id: tooClose ? 0x2101 : 0x2102,
      title: tooClose ? '👀 Con ngồi xa màn hình một chút nhé!' : '😴 Mắt con mỏi rồi',
      body: tooClose
          ? 'Mắt con đang ở quá gần màn hình. Hãy giữ máy cách mắt khoảng 30 cm (một gang tay rưỡi).'
          : 'Đã khuya rồi, con cất máy và đi ngủ thôi. Chúc con ngủ ngon!',
      channel: NotificationChannels.eyeCare,
    );
  }

  /// Hiệu chỉnh: trẻ cầm máy cách mắt 30 cm. Trả về thông báo lỗi, null nếu thành công.
  Future<String?> calibrate() async {
    final sampler = ref.read(faceSamplerProvider);
    if (!await sampler.hasPermission() && !await sampler.requestPermission()) {
      return 'Cần cho phép dùng camera để đo khoảng cách.';
    }
    final result = await sampler.sample(frames: 5);
    switch (result.error) {
      case SampleError.noCamera:
        return 'Máy này không có camera trước.';
      case SampleError.permissionDenied:
        return 'Cần cho phép dùng camera để đo khoảng cách.';
      case SampleError.cameraBusy:
      case SampleError.unsupported:
        return 'Chưa mở được camera, con thử lại nhé.';
      case null:
        break;
    }
    final sample = result.sample;
    if (sample == null) return 'Chưa thấy khuôn mặt của con. Con nhìn thẳng vào màn hình và thử lại nhé.';
    await ref.read(sharedPreferencesProvider).setDouble(PrefKeys.faceCalibrationRatio, sample.widthRatio);
    ref.invalidateSelf();
    return null;
  }

  Future<void> resetCalibration() async {
    await ref.read(sharedPreferencesProvider).remove(PrefKeys.faceCalibrationRatio);
    ref.invalidateSelf();
  }
}
