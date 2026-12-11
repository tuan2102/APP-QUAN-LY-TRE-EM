import 'dart:typed_data';

import '../../usage/domain/app_usage.dart';

/// Trạng thái một app trên máy trẻ do bố mẹ quyết định.
enum AppStatus {
  allowed('allowed', 'Được dùng'),
  blocked('blocked', 'Đã chặn'),

  /// App mới cài, đang chờ bố mẹ duyệt (khi bật "Khóa app mới đến khi duyệt").
  pending('pending', 'Chờ duyệt');

  const AppStatus(this.key, this.label);

  final String key;
  final String label;

  static AppStatus fromKey(String? key) =>
      values.firstWhere((s) => s.key == key, orElse: () => AppStatus.allowed);
}

/// Một app đã cài trên máy trẻ - document `children/{childId}/apps/{packageName}`.
///
/// Máy trẻ ghi: tên, nhóm tự phân loại, icon (PNG nhỏ), ngày cài, đã gỡ chưa.
/// Bố mẹ ghi: trạng thái, luôn được phép, giới hạn riêng, nhóm sửa tay.
class ManagedApp {
  const ManagedApp({
    required this.packageName,
    required this.appName,
    required this.autoCategory,
    this.categoryOverride,
    this.icon,
    this.installedAt,
    this.firstSeenAt,
    this.status = AppStatus.allowed,
    this.alwaysAllowed = false,
    this.dailyLimitMinutes,
    this.uninstalled = false,
  });

  final String packageName;
  final String appName;
  final AppCategory autoCategory;
  final AppCategory? categoryOverride;
  final Uint8List? icon;
  final DateTime? installedAt;
  final DateTime? firstSeenAt;
  final AppStatus status;
  final bool alwaysAllowed;

  /// Giới hạn riêng cho app mỗi ngày (phút); null = theo giới hạn chung.
  final int? dailyLimitMinutes;
  final bool uninstalled;

  AppCategory get category => categoryOverride ?? autoCategory;

  bool get isBlocked => status != AppStatus.allowed && !alwaysAllowed;

  static ManagedApp? fromMap(String id, Map<String, Object?> data) {
    final name = data[AppFields.appName];
    if (name is! String) return null;
    final override = data[AppFields.categoryOverride] as String?;
    final limit = data[AppFields.dailyLimitMinutes];
    final installed = data[AppFields.installedAt];
    return ManagedApp(
      packageName: id,
      appName: name,
      autoCategory: AppCategory.fromKey(data[AppFields.autoCategory] as String?),
      categoryOverride: override == null ? null : AppCategory.fromKey(override),
      icon: _bytes(data[AppFields.icon]),
      installedAt: installed is num ? DateTime.fromMillisecondsSinceEpoch(installed.toInt()) : null,
      firstSeenAt: _toDate(data[AppFields.firstSeenAt]),
      status: AppStatus.fromKey(data[AppFields.status] as String?),
      alwaysAllowed: data[AppFields.alwaysAllowed] == true,
      dailyLimitMinutes: limit is num && limit > 0 ? limit.toInt() : null,
      uninstalled: data[AppFields.uninstalled] == true,
    );
  }

  /// Firestore trả icon dạng `Blob` (có `.bytes`), drift/JSON dùng `Uint8List` hoặc `List<int>`.
  static Uint8List? _bytes(Object? value) {
    if (value == null) return null;
    if (value is Uint8List) return value;
    if (value is List) return Uint8List.fromList(value.whereType<int>().toList());
    try {
      return (value as dynamic).bytes as Uint8List;
    } catch (_) {
      return null;
    }
  }

  static DateTime? _toDate(Object? value) {
    if (value is DateTime) return value;
    try {
      return (value as dynamic)?.toDate() as DateTime?;
    } catch (_) {
      return null;
    }
  }
}

abstract final class AppFields {
  // Máy trẻ ghi
  static const appName = 'appName';
  static const autoCategory = 'autoCategory';
  static const icon = 'icon';
  static const installedAt = 'installedAt';
  static const firstSeenAt = 'firstSeenAt';
  static const uninstalled = 'uninstalled';
  static const deviceId = 'deviceId';

  // Bố mẹ ghi (máy trẻ chỉ được đặt status khi tạo: allowed/pending)
  static const status = 'status';
  static const alwaysAllowed = 'alwaysAllowed';
  static const dailyLimitMinutes = 'dailyLimitMinutes';
  static const categoryOverride = 'categoryOverride';
  static const updatedAt = 'updatedAt';
  static const updatedBy = 'updatedBy';
}

/// App trên máy trẻ do kênh native trả về.
class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.appName,
    required this.category,
    required this.installedAt,
    this.icon,
  });

  final String packageName;
  final String appName;
  final AppCategory category;
  final DateTime installedAt;
  final Uint8List? icon;
}
