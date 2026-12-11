/// Trạng thái yêu cầu "Xin thêm thời gian".
enum RequestStatus {
  pending('pending', 'Đang chờ bố mẹ'),
  approved('approved', 'Bố mẹ đã đồng ý'),
  denied('denied', 'Bố mẹ chưa đồng ý');

  const RequestStatus(this.key, this.label);

  final String key;
  final String label;

  static RequestStatus fromKey(String? key) =>
      values.firstWhere((s) => s.key == key, orElse: () => RequestStatus.pending);
}

/// Các mức thời gian trẻ được xin thêm.
const extraTimeOptions = [15, 30, 60];

/// Lý do gợi ý (trẻ bấm chọn nhanh, có thể tự viết thêm).
const extraTimeReasons = [
  'Con đang làm bài tập',
  'Con xem nốt video/phim',
  'Con chơi nốt ván game',
  'Con đang nói chuyện với bạn',
];

/// Độ dài tối đa của lý do (khớp Security Rules).
const extraTimeReasonMaxLength = 120;

/// Yêu cầu xin thêm giờ - document `children/{childId}/requests/{id}`.
class ExtraTimeRequest {
  const ExtraTimeRequest({
    required this.id,
    required this.deviceId,
    required this.minutes,
    required this.reason,
    required this.date,
    required this.status,
    this.packageName,
    this.appName,
    this.createdAt,
    this.respondedBy,
    this.respondedByName,
    this.respondedAt,
  });

  final String id;
  final String deviceId;
  final int minutes;
  final String reason;

  /// Ngày áp dụng `yyyy-MM-dd` (giờ được thêm chỉ có tác dụng trong ngày này).
  final String date;
  final RequestStatus status;

  /// Xin thêm cho riêng một app (khi app đó hết giờ); null = cộng vào giới hạn tổng.
  final String? packageName;
  final String? appName;
  final DateTime? createdAt;
  final String? respondedBy;
  final String? respondedByName;
  final DateTime? respondedAt;

  bool get isPending => status == RequestStatus.pending;

  static ExtraTimeRequest? fromMap(String id, Map<String, Object?> data) {
    final minutes = data[RequestFields.minutes];
    final date = data[RequestFields.date];
    if (minutes is! num || date is! String) return null;
    return ExtraTimeRequest(
      id: id,
      deviceId: (data[RequestFields.deviceId] as String?) ?? '',
      minutes: minutes.toInt(),
      reason: (data[RequestFields.reason] as String?) ?? '',
      date: date,
      status: RequestStatus.fromKey(data[RequestFields.status] as String?),
      packageName: data[RequestFields.packageName] as String?,
      appName: data[RequestFields.appName] as String?,
      createdAt: _toDate(data[RequestFields.createdAt]),
      respondedBy: data[RequestFields.respondedBy] as String?,
      respondedByName: data[RequestFields.respondedByName] as String?,
      respondedAt: _toDate(data[RequestFields.respondedAt]),
    );
  }

  static DateTime? _toDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      return (value as dynamic)?.toDate() as DateTime?;
    } catch (_) {
      return null;
    }
  }
}

abstract final class RequestFields {
  static const deviceId = 'deviceId';
  static const minutes = 'minutes';
  static const reason = 'reason';
  static const date = 'date';
  static const status = 'status';
  static const packageName = 'packageName';
  static const appName = 'appName';
  static const createdAt = 'createdAt';
  static const respondedBy = 'respondedBy';
  static const respondedByName = 'respondedByName';
  static const respondedAt = 'respondedAt';
}

/// Số phút được thêm hôm nay (chỉ tính yêu cầu đã được đồng ý).
/// Trả về (cộng vào tổng, cộng theo từng app).
({int total, Map<String, int> perApp}) approvedExtraMinutes(Iterable<ExtraTimeRequest> requests, String date) {
  var total = 0;
  final perApp = <String, int>{};
  for (final r in requests) {
    if (r.date != date || r.status != RequestStatus.approved) continue;
    final pkg = r.packageName;
    if (pkg == null) {
      total += r.minutes;
    } else {
      perApp[pkg] = (perApp[pkg] ?? 0) + r.minutes;
    }
  }
  return (total: total, perApp: perApp);
}
