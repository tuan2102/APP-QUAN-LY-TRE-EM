import 'dart:math' as math;
import 'dart:typed_data';

// Bảo vệ mắt và tư thế (Bước 12 + Nhóm 1). Mọi phép tính ở đây là Dart thuần để dễ kiểm thử.
// Đầu vào chỉ là CON SỐ (kích thước mặt, góc đầu, xác suất mở mắt, độ sáng, trọng lực): không có ảnh.

// =============================================================================== Số đo đầu vào

/// Một khuôn mặt đo từ camera trước.
class FaceSample {
  const FaceSample({
    required this.widthRatio,
    this.eyeDistanceRatio,
    this.leftEyeOpen,
    this.rightEyeOpen,
    this.headPitch,
    this.headRoll,
    this.portraitFrame = true,
  });

  /// Bề rộng khuôn mặt / cạnh ngắn của ảnh, 0..1.
  final double widthRatio;

  /// Khoảng cách giữa hai mắt (điểm mốc ML Kit) / cạnh ngắn của ảnh, đã bù khi trẻ hơi quay mặt.
  /// Chính xác hơn bề rộng khuôn mặt (không phụ thuộc tóc, cằm, góc quay); null nếu không thấy đủ 2 mắt.
  final double? eyeDistanceRatio;

  /// Xác suất mắt đang mở (ML Kit), null nếu không đo được.
  final double? leftEyeOpen;
  final double? rightEyeOpen;

  /// Euler X (độ): dương = mặt ngửa lên so với hướng nhìn thẳng vào camera, âm = cúi xuống.
  final double? headPitch;

  /// Euler Z (độ): mặt nghiêng trong khung hình.
  final double? headRoll;

  /// true = tìm thấy mặt khi xoay ảnh theo chiều DỌC của máy (mặt trẻ thẳng hàng với máy).
  /// false = chỉ thấy khi xoay theo chiều ngang (trẻ cầm máy ngang).
  final bool portraitFrame;

  double? get eyesOpen {
    final l = leftEyeOpen;
    final r = rightEyeOpen;
    if (l == null && r == null) return null;
    if (l == null) return r;
    if (r == null) return l;
    return (l + r) / 2;
  }

  /// Gộp nhiều khung hình thành 1 số đo: lấy trung vị từng đại lượng để bớt nhiễu
  /// (một khung đúng lúc chớp mắt không làm "mắt lim dim").
  static FaceSample? median(List<FaceSample> samples) {
    if (samples.isEmpty) return null;
    final eyes = _median(samples.map((s) => s.eyesOpen));
    return FaceSample(
      widthRatio: _median(samples.map((s) => s.widthRatio))!,
      eyeDistanceRatio: _median(samples.map((s) => s.eyeDistanceRatio)),
      leftEyeOpen: eyes,
      rightEyeOpen: eyes,
      headPitch: _median(samples.map((s) => s.headPitch)),
      headRoll: _median(samples.map((s) => s.headRoll)),
      portraitFrame: samples.where((s) => s.portraitFrame).length * 2 >= samples.length,
    );
  }
}

double? _median(Iterable<double?> values) {
  final list = values.whereType<double>().toList()..sort();
  if (list.isEmpty) return null;
  final mid = list.length ~/ 2;
  return list.length.isOdd ? list[mid] : (list[mid - 1] + list[mid]) / 2;
}

double _deg(double radians) => radians * 180 / math.pi;

/// Trọng lực đo bằng cảm biến (m/s²) theo trục của máy:
/// x sang phải, y lên phía trên màn hình, z hướng ra khỏi màn hình (về phía mặt trẻ).
class DeviceTilt {
  const DeviceTilt(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  double get _g => math.sqrt(x * x + y * y + z * z);

  /// Máy gần như đứng yên (độ lớn gần 9,8 m/s²) thì góc nghiêng mới đáng tin.
  bool get isSteady {
    final g = _g;
    return g > 7 && g < 12.5;
  }

  /// Góc (độ) của hướng từ mắt tới màn hình so với phương ngang:
  /// 0 = máy dựng đứng trước mặt; -90 = máy nằm ngửa phía dưới (nhìn thẳng xuống);
  /// +90 = máy úp phía trên mặt (trẻ nằm ngửa giơ máy lên).
  double get viewElevation => -_deg(math.asin((z / _g).clamp(-1.0, 1.0)));

  /// Máy xoay quanh trục vuông góc màn hình (độ): 0 = cầm dọc, ±90 = cầm ngang, ±180 = lộn ngược.
  /// null khi máy gần nằm phẳng (không xác định được).
  double? get screenRoll {
    final g = _g;
    if (g == 0 || math.sqrt(x * x + y * y) < g * 0.5) return null;
    return _deg(math.atan2(x, y));
  }

  bool get isSideways {
    final roll = screenRoll?.abs();
    return roll != null && roll >= 60 && roll <= 120;
  }
}

/// Đếm chớp mắt từ xác suất mở mắt của các khung hình liên tiếp (mở -> nhắm -> mở).
class BlinkCounter {
  /// Dưới mức này coi là nhắm, trên [openAbove] coi là mở (khoảng giữa giữ trạng thái cũ để khỏi đếm nhầm).
  static const closedBelow = 0.3;
  static const openAbove = 0.6;

  /// Nhắm lâu hơn thế này thì không phải chớp mắt (nhắm mắt nghỉ / ngủ gật).
  static const maxBlink = Duration(milliseconds: 800);

  /// Hai khung hình cách nhau quá xa (máy chậm, mất mặt) thì không nối tiếp được.
  static const maxFrameGap = Duration(milliseconds: 500);

  int blinks = 0;

  /// Tổng thời gian thật sự nhìn thấy mặt (dùng để tính số lần chớp mỗi phút).
  Duration faceTime = Duration.zero;

  bool? _open;
  Duration? _closedAt;
  Duration? _lastAt;

  /// [at]: thời điểm khung hình tính từ lúc bắt đầu đo; [eyesOpen]: null = khung không thấy mặt.
  void add(Duration at, double? eyesOpen) {
    if (eyesOpen == null) {
      _open = null;
      _lastAt = null;
      return;
    }
    final last = _lastAt;
    if (last != null && at - last <= maxFrameGap) {
      faceTime += at - last;
    } else {
      _open = null; // đứt quãng -> không biết trước đó mắt mở hay nhắm
    }
    _lastAt = at;

    if (eyesOpen >= openAbove) {
      final closedAt = _closedAt;
      if (_open == false && closedAt != null && at - closedAt <= maxBlink) blinks++;
      _open = true;
    } else if (eyesOpen <= closedBelow && _open == true) {
      _open = false;
      _closedAt = at;
    }
  }

  BlinkStats get stats => BlinkStats(blinks: blinks, faceTime: faceTime);
}

class BlinkStats {
  const BlinkStats({required this.blinks, required this.faceTime});

  final int blinks;
  final Duration faceTime;

  double? get perMinute =>
      faceTime.inMilliseconds <= 0 ? null : blinks * 60000 / faceTime.inMilliseconds;
}

/// Độ sáng trung bình (0..255) của kênh Y (độ sáng) trong ảnh NV21/YUV, lấy mẫu thưa cho nhanh.
double meanLuma(Uint8List bytes, {required int width, required int height, required int bytesPerRow, int step = 4}) {
  var sum = 0;
  var count = 0;
  for (var row = 0; row < height; row += step) {
    final start = row * bytesPerRow;
    if (start >= bytes.length) break;
    final end = math.min(start + width, bytes.length);
    for (var i = start; i < end; i += step) {
      sum += bytes[i];
      count++;
    }
  }
  return count == 0 ? 0 : sum / count;
}

/// Kết quả một lần kiểm tra (vài khung hình + cảm biến).
class EyeReading {
  const EyeReading({this.face, this.tilt, this.lux, this.frameLuma, this.blinks});

  /// null = không thấy mặt.
  final FaceSample? face;
  final DeviceTilt? tilt;

  /// Cảm biến ánh sáng (lux), null nếu máy không có.
  final double? lux;

  /// Độ sáng trung bình khung hình camera (0..255), dùng khi không có cảm biến ánh sáng.
  final double? frameLuma;

  /// Chỉ có khi lần này quay liên tục để đếm chớp mắt.
  final BlinkStats? blinks;
}

// =============================================================================== Ngưỡng

/// Khoảng cách lúc hiệu chỉnh: trẻ cầm máy cách mắt 30 cm.
const calibrationDistanceCm = 30.0;

/// 1. Gần hơn mức này là "quá gần"; phải quá gần liên tục [tooCloseHold] mới nhắc.
const tooCloseDistanceCm = 25.0;
const tooCloseHold = Duration(seconds: 10);

/// 2. Sau 21 giờ, mắt lim dim [sleepyHitsToRemind] lần trong [sleepyWindow] thì nhắc đi ngủ.
const sleepyAfterHour = 21;
const sleepyUntilHour = 5;
const sleepyEyeThreshold = 0.35;
const sleepyHitsToRemind = 3;
const sleepyWindow = Duration(minutes: 15);

/// Từ 21 giờ tối đến 5 giờ sáng.
bool isLateNight(DateTime time) => time.hour >= sleepyAfterHour || time.hour < sleepyUntilHour;

/// 3. Ít chớp mắt: cứ [blinkBurstEvery] quay liên tục [blinkBurstLength] để đếm; đủ [blinkMinFaceTime]
/// nhìn thấy mặt (trong [blinkWindow]) mà dưới [lowBlinksPerMinute] lần/phút thì nhắc.
/// (Bình thường người ta chớp 10-20 lần/phút; dán mắt vào màn hình có thể chỉ còn 3-5 lần.)
const blinkBurstLength = Duration(seconds: 20);
const blinkBurstEvery = Duration(minutes: 2);
const blinkMinFaceTime = Duration(seconds: 40);
const blinkWindow = Duration(minutes: 10);
const lowBlinksPerMinute = 5.0;

/// 4. Cúi đầu: mặt hướng xuống dưới phương ngang quá [headDownBelowDeg] độ liên tục [headDownHold].
/// (Đầu cúi 45° làm cổ chịu sức nặng gấp 4-5 lần bình thường.)
const headDownBelowDeg = -45.0;
const headDownHold = Duration(minutes: 3);

/// 5. Nằm dùng máy: mặt ngửa lên trên [lyingBackAboveDeg] độ (nằm ngửa giơ máy) hoặc đầu nằm nghiêng
/// (máy xoay ngang theo trọng lực mà mặt vẫn thẳng hàng với máy), liên tục [lyingHold].
const lyingBackAboveDeg = 45.0;
const lyingSideMaxFaceRollDeg = 25.0;
const lyingHold = Duration(minutes: 2);

/// 6. Phòng quá tối: cảm biến ánh sáng dưới [tooDarkLux] lux (hoặc khung hình tối hơn [tooDarkLuma]/255
/// nếu máy không có cảm biến) liên tục [tooDarkHold]. Đọc sách cần khoảng 300 lux.
const tooDarkLux = 10.0;
const tooDarkLuma = 40.0;
const tooDarkHold = Duration(minutes: 1);

/// Không biết (không thấy mặt / không đọc được) quá lâu thì đếm lại từ đầu.
const sustainedMaxGap = Duration(minutes: 2);

/// Sau khi nhắc một việc, chờ chừng này mới nhắc lại đúng việc đó.
const reminderCooldown = Duration(minutes: 15);

/// Hai lời nhắc khác loại cách nhau ít nhất chừng này (trừ "quá gần" là nhắc ngay).
const reminderGap = Duration(minutes: 1);

// =============================================================================== Kết luận

/// Các việc app có thể nhắc, theo thứ tự ưu tiên khi nhiều việc cùng lúc.
enum EyeReminderKind { tooClose, sleepy, lyingDown, headDown, tooDark, fewBlinks }

/// Ước lượng khoảng cách (cm) theo kích thước trong ảnh: to gấp đôi = gần gấp đôi
/// (mô hình camera lỗ kim, kích thước ảnh tỉ lệ nghịch với khoảng cách).
double estimateDistanceCm({required double calibrationRatio, required double widthRatio}) {
  if (widthRatio <= 0 || calibrationRatio <= 0) return double.infinity;
  return calibrationDistanceCm * calibrationRatio / widthRatio;
}

/// Hướng mặt trẻ so với phương ngang (độ, âm = cúi): góc nghiêng của máy + góc đầu so với camera.
/// Chỉ Euler X thì chưa đủ: khi trẻ cúi nhìn máy đặt trên đùi, mặt vẫn nhìn thẳng vào camera (Euler X ≈ 0).
/// Không có cảm biến thì coi như máy dựng đứng (chỉ dùng Euler X).
double? headElevationDeg(FaceSample face, DeviceTilt? tilt) {
  final pitch = face.headPitch;
  if (pitch == null) return null;
  final view = tilt != null && tilt.isSteady ? tilt.viewElevation : 0.0;
  return view + pitch;
}

enum Posture { upright, headDown, lyingDown }

/// Tư thế từ một lần đo; null nếu không đủ dữ liệu.
Posture? postureOf(FaceSample face, DeviceTilt? tilt) {
  final elevation = headElevationDeg(face, tilt);
  final steady = tilt != null && tilt.isSteady;
  final lyingSide = steady &&
      tilt.isSideways &&
      face.portraitFrame &&
      (face.headRoll ?? 0).abs() <= lyingSideMaxFaceRollDeg;
  if (lyingSide || (elevation != null && elevation >= lyingBackAboveDeg)) return Posture.lyingDown;
  if (elevation == null) return null;
  if (elevation <= headDownBelowDeg) return Posture.headDown;
  return Posture.upright;
}

/// Phòng có quá tối không; null nếu không đo được.
bool? isTooDark(EyeReading reading) {
  final lux = reading.lux;
  if (lux != null) return lux < tooDarkLux;
  final luma = reading.frameLuma;
  if (luma != null) return luma < tooDarkLuma;
  return null;
}

/// Kết quả xử lý một lần đo.
class EyeGuardVerdict {
  const EyeGuardVerdict._({this.reminder, this.checkCloser = false});

  const EyeGuardVerdict.remind(EyeReminderKind this.reminder) : checkCloser = false;

  /// Bình thường hoặc chưa đủ lâu để nhắc.
  static const ok = EyeGuardVerdict._();

  /// Vừa thấy quá gần: đo dày hơn để xác nhận trong [tooCloseHold].
  static const checkCloserSoon = EyeGuardVerdict._(checkCloser: true);

  final EyeReminderKind? reminder;
  final bool checkCloser;

  @override
  bool operator ==(Object other) =>
      other is EyeGuardVerdict && other.reminder == reminder && other.checkCloser == checkCloser;

  @override
  int get hashCode => Object.hash(reminder, checkCloser);

  @override
  String toString() => reminder != null ? 'remind(${reminder!.name})' : (checkCloser ? 'checkCloser' : 'ok');
}

/// Điều kiện phải đúng liên tục một khoảng thời gian (cho phép vài lần "không biết" xen giữa).
class _Sustained {
  DateTime? _since;
  DateTime? _lastTrue;

  /// [holds]: true/false = đo được; null = không biết (không thấy mặt...).
  void update(bool? holds, DateTime now) {
    if (holds == true) {
      _since ??= now;
      _lastTrue = now;
    } else if (holds == false) {
      reset();
    } else if (_lastTrue != null && now.difference(_lastTrue!) > sustainedMaxGap) {
      reset();
    }
  }

  /// Đúng ở lần đo này và đã kéo dài ít nhất [hold].
  bool heldFor(Duration hold, DateTime now) =>
      _since != null && _lastTrue == now && now.difference(_since!) >= hold;

  void reset() {
    _since = null;
    _lastTrue = null;
  }
}

/// Bộ đếm thuần Dart: nhận từng lần đo, quyết định khi nào nhắc việc gì.
class EyeGuardTracker {
  EyeGuardTracker({required this.calibrationRatio, this.calibrationEyeRatio});

  /// Mốc 30 cm theo bề rộng khuôn mặt (luôn có) và theo khoảng cách 2 mắt (nếu đo được lúc hiệu chỉnh).
  final double calibrationRatio;
  final double? calibrationEyeRatio;

  DateTime? _closeSince;
  final _sleepyHits = <DateTime>[];
  final _blinkBursts = <(DateTime, BlinkStats)>[];
  DateTime? _lastBurst;
  var _failedBursts = 0;
  final _headDown = _Sustained();
  final _lying = _Sustained();
  final _dark = _Sustained();
  final _lastReminded = <EyeReminderKind, DateTime>{};
  DateTime? _lastAnyReminder;

  /// Số đo gần nhất (để hiện cho trẻ xem), null nếu không đo được.
  double? lastDistanceCm;
  Posture? lastPosture;
  bool? lastTooDark;
  double? lastBlinksPerMinute;

  /// Khoảng cách mắt - màn hình: ưu tiên khoảng cách 2 mắt, không có thì dùng bề rộng mặt.
  double distanceCm(FaceSample face) {
    final calEye = calibrationEyeRatio;
    final eye = face.eyeDistanceRatio;
    if (calEye != null && calEye > 0 && eye != null && eye > 0) {
      return calibrationDistanceCm * calEye / eye;
    }
    return estimateDistanceCm(calibrationRatio: calibrationRatio, widthRatio: face.widthRatio);
  }

  /// Lần đo này có nên quay liên tục để đếm chớp mắt không.
  bool wantsBlinkBurst(DateTime now) =>
      _failedBursts < 3 && (_lastBurst == null || now.difference(_lastBurst!) >= blinkBurstEvery);

  void noteBurstStarted(DateTime now) => _lastBurst = now;

  /// Máy xử lý quá chậm để đếm chớp mắt: thử lại vài lần rồi thôi.
  void noteBurstFailed() => _failedBursts++;

  EyeGuardVerdict add(EyeReading reading, DateTime now) {
    final face = reading.face;
    final ready = <EyeReminderKind>{};
    var checkCloser = false;

    // 6. Phòng tối: không cần thấy mặt
    final dark = isTooDark(reading);
    lastTooDark = dark;
    _dark.update(dark, now);
    if (_dark.heldFor(tooDarkHold, now)) ready.add(EyeReminderKind.tooDark);

    // 3. Ít chớp mắt
    final blinks = reading.blinks;
    if (blinks != null && blinks.faceTime > Duration.zero) _blinkBursts.add((now, blinks));
    _blinkBursts.removeWhere((b) => now.difference(b.$1) > blinkWindow);
    final blinkRate = _blinkRate();
    if (blinks != null) lastBlinksPerMinute = blinks.perMinute ?? lastBlinksPerMinute;
    if (blinkRate != null) {
      if (blinkRate < lowBlinksPerMinute) {
        ready.add(EyeReminderKind.fewBlinks);
      } else if (_blinkBursts.length > 1) {
        // Đủ dữ liệu và chớp mắt bình thường: chỉ giữ lần đo mới nhất cho lần xét sau
        _blinkBursts.removeRange(0, _blinkBursts.length - 1);
      }
    }

    if (face == null) {
      // Không thấy mặt (trẻ quay đi / úp máy): "quá gần" đếm lại, tư thế thì chờ thêm
      _closeSince = null;
      lastDistanceCm = null;
      lastPosture = null;
      _headDown.update(null, now);
      _lying.update(null, now);
    } else {
      final distance = distanceCm(face);
      lastDistanceCm = distance;

      // 2. Lim dim sau 21 giờ
      final eyes = face.eyesOpen;
      if (isLateNight(now) && eyes != null && eyes < sleepyEyeThreshold) {
        _sleepyHits
          ..add(now)
          ..removeWhere((t) => now.difference(t) > sleepyWindow);
        if (_sleepyHits.length >= sleepyHitsToRemind) ready.add(EyeReminderKind.sleepy);
      }

      // 4, 5. Tư thế
      final posture = postureOf(face, reading.tilt);
      lastPosture = posture;
      _headDown.update(posture == null ? null : posture == Posture.headDown, now);
      _lying.update(posture == null ? null : posture == Posture.lyingDown, now);
      if (_headDown.heldFor(headDownHold, now)) ready.add(EyeReminderKind.headDown);
      if (_lying.heldFor(lyingHold, now)) ready.add(EyeReminderKind.lyingDown);

      // 1. Quá gần
      if (distance < tooCloseDistanceCm) {
        final since = _closeSince ??= now;
        if (now.difference(since) >= tooCloseHold) {
          ready.add(EyeReminderKind.tooClose);
        } else {
          checkCloser = true;
        }
      } else {
        _closeSince = null;
      }
    }

    // Chọn 1 việc quan trọng nhất; việc khác vẫn giữ trạng thái và nhắc ở lần đo sau
    for (final kind in EyeReminderKind.values) {
      if (ready.contains(kind) && _canRemind(kind, now)) {
        _markReminded(kind, now);
        // Vẫn đang nghi quá gần thì giữ nhịp đo dày
        return EyeGuardVerdict._(reminder: kind, checkCloser: checkCloser);
      }
    }
    return checkCloser ? EyeGuardVerdict.checkCloserSoon : EyeGuardVerdict.ok;
  }

  double? _blinkRate() {
    var blinks = 0;
    var faceMs = 0;
    for (final (_, stats) in _blinkBursts) {
      blinks += stats.blinks;
      faceMs += stats.faceTime.inMilliseconds;
    }
    if (faceMs < blinkMinFaceTime.inMilliseconds) return null;
    return blinks * 60000 / faceMs;
  }

  /// Ban đêm, "nằm dùng máy" và "đi ngủ" là cùng một lời nhắc -> dùng chung thời gian chờ.
  Iterable<EyeReminderKind> _sameGroup(EyeReminderKind kind, DateTime now) => switch (kind) {
    EyeReminderKind.sleepy || EyeReminderKind.lyingDown when isLateNight(now) => const [
      EyeReminderKind.sleepy,
      EyeReminderKind.lyingDown,
    ],
    _ => [kind],
  };

  bool _canRemind(EyeReminderKind kind, DateTime now) {
    if (kind == EyeReminderKind.tooClose) return true;
    final lastAny = _lastAnyReminder;
    if (lastAny != null && now.difference(lastAny) < reminderGap) return false;
    final cooldown = kind == EyeReminderKind.sleepy ? sleepyWindow : reminderCooldown;
    for (final k in _sameGroup(kind, now)) {
      final last = _lastReminded[k];
      if (last != null && now.difference(last) < cooldown) return false;
    }
    return true;
  }

  void _markReminded(EyeReminderKind kind, DateTime now) {
    _lastReminded[kind] = now;
    _lastAnyReminder = now;
    switch (kind) {
      case EyeReminderKind.tooClose:
        _closeSince = null;
      case EyeReminderKind.sleepy:
        _sleepyHits.clear();
      case EyeReminderKind.lyingDown:
        _lying.reset();
        if (isLateNight(now)) _sleepyHits.clear();
      case EyeReminderKind.headDown:
        _headDown.reset();
      case EyeReminderKind.tooDark:
        _dark.reset();
      case EyeReminderKind.fewBlinks:
        _blinkBursts.clear();
    }
  }
}

// =============================================================================== Lời nhắc

/// Nội dung lời nhắc (dùng chung cho thông báo và hộp thoại trên máy trẻ).
({String title, String body}) eyeReminderText(EyeReminderKind kind, {required bool lateNight}) => switch (kind) {
  EyeReminderKind.tooClose => (
    title: 'Con ngồi xa màn hình một chút nhé!',
    body: 'Mắt con đang ở quá gần màn hình. Hãy giữ máy cách mắt khoảng 30 cm (một gang tay rưỡi).',
  ),
  EyeReminderKind.sleepy => (
    title: 'Mắt con mỏi rồi',
    body: 'Đã khuya rồi, con cất máy và đi ngủ thôi. Chúc con ngủ ngon!',
  ),
  EyeReminderKind.lyingDown when lateNight => (
    title: 'Đến giờ đi ngủ rồi con ơi',
    body: 'Con đang nằm dùng máy mà đã khuya rồi. Cất máy đi và ngủ thôi nhé. Chúc con ngủ ngon!',
  ),
  EyeReminderKind.lyingDown => (
    title: 'Con ngồi dậy dùng máy nhé!',
    body: 'Nằm dùng máy dễ mỏi mắt và đau cổ. Con ngồi dậy, lưng thẳng rồi dùng tiếp nhé.',
  ),
  EyeReminderKind.headDown => (
    title: 'Ngẩng đầu lên nào con!',
    body: 'Con cúi đầu lâu quá rồi. Hãy ngồi thẳng và đưa máy lên ngang tầm mắt để cổ không bị đau.',
  ),
  EyeReminderKind.tooDark => (
    title: 'Phòng tối quá con ơi',
    body: 'Xem màn hình trong phòng tối rất hại mắt. Con bật đèn lên rồi dùng tiếp nhé.',
  ),
  EyeReminderKind.fewBlinks => (
    title: 'Chớp mắt vài lần nhé!',
    body: 'Con nhìn màn hình chăm chú quá nên ít chớp mắt, mắt sẽ bị khô. '
        'Chớp mắt thật chậm 5 lần rồi nhìn ra xa một chút nhé.',
  ),
};
