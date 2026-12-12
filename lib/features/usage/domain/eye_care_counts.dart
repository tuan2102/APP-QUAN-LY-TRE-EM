import '../../../core/firebase/firestore_schema.dart';
import '../../eye_care/domain/eye_guard_logic.dart';

/// Số lần app đã nhắc trẻ về mắt và tư thế (Bước 12 + Nhóm 1).
/// Đây là dữ liệu DUY NHẤT về camera được gửi cho bố mẹ: chỉ là con số, không có ảnh hay khuôn mặt.
class EyeCareCounts {
  const EyeCareCounts([this._counts = const {}]);

  final Map<EyeReminderKind, int> _counts;

  static const empty = EyeCareCounts();

  /// Tên trường trong tài liệu `usage/{date}_{deviceId}`.
  static String fieldOf(EyeReminderKind kind) => switch (kind) {
    EyeReminderKind.tooClose => UsageFields.eyeTooClose,
    EyeReminderKind.sleepy => UsageFields.eyeSleepy,
    EyeReminderKind.fewBlinks => UsageFields.eyeFewBlinks,
    EyeReminderKind.headDown => UsageFields.eyeHeadDown,
    EyeReminderKind.lyingDown => UsageFields.eyeLyingDown,
    EyeReminderKind.tooDark => UsageFields.eyeTooDark,
  };

  factory EyeCareCounts.fromFirestore(Map<String, dynamic> data) => EyeCareCounts({
    for (final kind in EyeReminderKind.values)
      if ((data[fieldOf(kind)] as num?)?.toInt() case final int n when n > 0) kind: n,
  });

  Map<String, int> toFirestore() => {for (final kind in EyeReminderKind.values) fieldOf(kind): this[kind]};

  int operator [](EyeReminderKind kind) => _counts[kind] ?? 0;

  int get total => _counts.values.fold(0, (sum, n) => sum + n);

  bool get isEmpty => total == 0;

  EyeCareCounts operator +(EyeCareCounts other) => EyeCareCounts({
    for (final kind in EyeReminderKind.values)
      if (this[kind] + other[kind] > 0) kind: this[kind] + other[kind],
  });

  EyeCareCounts increment(EyeReminderKind kind) => EyeCareCounts({..._counts, kind: this[kind] + 1});

  @override
  bool operator ==(Object other) =>
      other is EyeCareCounts && EyeReminderKind.values.every((k) => this[k] == other[k]);

  @override
  int get hashCode => Object.hashAll(EyeReminderKind.values.map((k) => this[k]));

  @override
  String toString() => 'EyeCareCounts(${toFirestore()})';
}
