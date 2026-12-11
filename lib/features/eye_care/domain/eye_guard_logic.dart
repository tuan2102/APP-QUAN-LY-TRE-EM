/// Một lần đo từ camera trước: chỉ giữ CON SỐ, không giữ ảnh.
class FaceSample {
  const FaceSample({required this.widthRatio, this.leftEyeOpen, this.rightEyeOpen});

  /// Bề rộng khuôn mặt / bề rộng ảnh (đã xoay đúng chiều), 0..1.
  final double widthRatio;

  /// Xác suất mắt đang mở (ML Kit), null nếu không đo được.
  final double? leftEyeOpen;
  final double? rightEyeOpen;

  double? get eyesOpen {
    final l = leftEyeOpen;
    final r = rightEyeOpen;
    if (l == null && r == null) return null;
    if (l == null) return r;
    if (r == null) return l;
    return (l + r) / 2;
  }
}

/// Khoảng cách lúc hiệu chỉnh: trẻ cầm máy cách mắt 30 cm.
const calibrationDistanceCm = 30.0;

/// Gần hơn mức này là "quá gần".
const tooCloseDistanceCm = 25.0;

/// Phải quá gần liên tục chừng này mới nhắc (tránh nhắc khi trẻ chỉ cúi xuống một chút).
const tooCloseHold = Duration(seconds: 10);

/// Sau giờ này mắt nhắm/lim dim nhiều lần thì nhắc đi ngủ.
const sleepyAfterHour = 21;

/// Đêm khuya tính đến trước giờ này sáng hôm sau.
const sleepyUntilHour = 5;

/// Từ 21 giờ tối đến 5 giờ sáng.
bool isLateNight(DateTime time) => time.hour >= sleepyAfterHour || time.hour < sleepyUntilHour;

/// Xác suất mở mắt dưới mức này coi là "lim dim".
const sleepyEyeThreshold = 0.35;

/// Số lần lim dim trong [sleepyWindow] thì nhắc.
const sleepyHitsToRemind = 3;
const sleepyWindow = Duration(minutes: 15);

/// Ước lượng khoảng cách (cm) theo kích thước khuôn mặt: khuôn mặt to gấp đôi = gần gấp đôi
/// (mô hình camera lỗ kim, kích thước ảnh tỉ lệ nghịch với khoảng cách).
double estimateDistanceCm({required double calibrationRatio, required double widthRatio}) {
  if (widthRatio <= 0 || calibrationRatio <= 0) return double.infinity;
  return calibrationDistanceCm * calibrationRatio / widthRatio;
}

/// Kết quả xử lý một lần đo.
enum EyeGuardVerdict {
  /// Bình thường hoặc không thấy mặt.
  ok,

  /// Vừa phát hiện quá gần: đo dày hơn để xác nhận trong 10 giây.
  checkCloser,

  /// Đã quá gần liên tục 10 giây -> nhắc ngồi xa.
  remindTooClose,

  /// Lim dim nhiều lần sau 21 giờ -> nhắc đi ngủ.
  remindSleepy,
}

/// Bộ đếm thuần Dart (dễ kiểm thử): nhận từng lần đo, quyết định khi nào nhắc.
class EyeGuardTracker {
  EyeGuardTracker({required this.calibrationRatio});

  final double calibrationRatio;

  DateTime? _closeSince;
  final _sleepyHits = <DateTime>[];
  DateTime? _lastSleepyReminder;

  /// Khoảng cách lần đo gần nhất (cm), null nếu không thấy mặt.
  double? lastDistanceCm;

  EyeGuardVerdict add(FaceSample? sample, DateTime now) {
    if (sample == null) {
      // Không thấy mặt (trẻ quay đi / úp máy) -> bắt đầu lại
      _closeSince = null;
      lastDistanceCm = null;
      return EyeGuardVerdict.ok;
    }

    final distance = estimateDistanceCm(calibrationRatio: calibrationRatio, widthRatio: sample.widthRatio);
    lastDistanceCm = distance;

    // Mắt lim dim sau 21 giờ
    final eyes = sample.eyesOpen;
    if (isLateNight(now) && eyes != null && eyes < sleepyEyeThreshold) {
      _sleepyHits
        ..add(now)
        ..removeWhere((t) => now.difference(t) > sleepyWindow);
      final recentlyReminded =
          _lastSleepyReminder != null && now.difference(_lastSleepyReminder!) < sleepyWindow;
      if (_sleepyHits.length >= sleepyHitsToRemind && !recentlyReminded) {
        _sleepyHits.clear();
        _lastSleepyReminder = now;
        return EyeGuardVerdict.remindSleepy;
      }
    }

    if (distance >= tooCloseDistanceCm) {
      _closeSince = null;
      return EyeGuardVerdict.ok;
    }
    final since = _closeSince ??= now;
    if (now.difference(since) >= tooCloseHold) {
      _closeSince = null;
      return EyeGuardVerdict.remindTooClose;
    }
    return EyeGuardVerdict.checkCloser;
  }
}
