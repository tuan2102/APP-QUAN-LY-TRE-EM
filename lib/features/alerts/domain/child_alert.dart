/// Loại cảnh báo máy trẻ gửi cho bố mẹ.
enum AlertType {
  blockedApp('blocked_app'),
  newApp('new_app'),
  other('other');

  const AlertType(this.key);

  final String key;

  static AlertType fromKey(String? key) =>
      values.firstWhere((t) => t.key == key, orElse: () => AlertType.other);
}

/// Cảnh báo - document `children/{childId}/alerts/{id}`.
class ChildAlert {
  const ChildAlert({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.packageName,
    this.createdAt,
    this.isRead = false,
  });

  final String id;
  final AlertType type;
  final String title;
  final String message;
  final String? packageName;
  final DateTime? createdAt;
  final bool isRead;

  static ChildAlert? fromMap(String id, Map<String, Object?> data) {
    final title = data[AlertFields.title];
    if (title is! String) return null;
    DateTime? createdAt;
    final raw = data[AlertFields.createdAt];
    if (raw is DateTime) {
      createdAt = raw;
    } else {
      try {
        createdAt = (raw as dynamic)?.toDate() as DateTime?;
      } catch (_) {}
    }
    return ChildAlert(
      id: id,
      type: AlertType.fromKey(data[AlertFields.type] as String?),
      title: title,
      message: (data[AlertFields.message] as String?) ?? '',
      packageName: data[AlertFields.packageName] as String?,
      createdAt: createdAt,
      isRead: data[AlertFields.isRead] == true,
    );
  }
}

abstract final class AlertFields {
  static const type = 'type';
  static const title = 'title';
  static const message = 'message';
  static const packageName = 'packageName';
  static const deviceId = 'deviceId';
  static const createdAt = 'createdAt';
  static const isRead = 'isRead';
}
