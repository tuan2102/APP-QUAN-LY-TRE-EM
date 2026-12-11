import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'child_profile.freezed.dart';

/// Giới tính của trẻ; [storageKey] khớp với Security Rules (`male`, `female`, `other`).
enum Gender {
  male('male', 'Nam'),
  female('female', 'Nữ'),
  other('other', 'Khác');

  const Gender(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static Gender fromStorageKey(String? key) {
    for (final value in values) {
      if (value.storageKey == key) return value;
    }
    return Gender.other;
  }
}

/// Quyền của một phụ huynh với hồ sơ trẻ (Bước 8).
enum ParentRole {
  /// Phụ huynh chính (người tạo hồ sơ): toàn quyền, mời/xóa phụ huynh khác.
  owner('owner', 'Phụ huynh chính'),

  /// Được sửa luật: đặt giới hạn, duyệt yêu cầu, chặn app.
  editor('editor', 'Được sửa luật'),

  /// Chỉ xem: xem thống kê, cảnh báo; không thay đổi gì.
  viewer('viewer', 'Chỉ xem');

  const ParentRole(this.key, this.label);

  final String key;
  final String label;

  static ParentRole fromKey(String? key) =>
      values.firstWhere((r) => r.key == key, orElse: () => ParentRole.viewer);
}

/// Hồ sơ trẻ - document `children/{id}` trên Firestore.
@freezed
sealed class ChildProfile with _$ChildProfile {
  const ChildProfile._();

  const factory ChildProfile({
    required String id,
    required String name,
    required DateTime birthDate,
    required Gender gender,
    String? photoUrl,
    String? photoPath,
    required String ownerId,
    @Default(<String>[]) List<String> parentIds,

    /// Vai trò của phụ huynh phụ `{uid: editor | viewer}`.
    @Default(<String, String>{}) Map<String, String> parentRoles,

    /// Tên hiển thị của các phụ huynh `{uid: tên}`.
    @Default(<String, String>{}) Map<String, String> parentNames,
  }) = _ChildProfile;

  bool isOwnedBy(String? uid) => uid != null && uid == ownerId;

  ParentRole? roleOf(String? uid) {
    if (uid == null || !parentIds.contains(uid)) return null;
    if (uid == ownerId) return ParentRole.owner;
    return ParentRole.fromKey(parentRoles[uid]);
  }

  /// Được sửa luật, duyệt yêu cầu xin thêm giờ, chặn app.
  bool canEditRules(String? uid) {
    final role = roleOf(uid);
    return role == ParentRole.owner || role == ParentRole.editor;
  }
}

/// Thông tin người dùng nhập ở màn hình Thêm/Sửa hồ sơ.
class ChildProfileInput {
  const ChildProfileInput({
    required this.name,
    required this.birthDate,
    required this.gender,
  });

  final String name;
  final DateTime birthDate;
  final Gender gender;
}

/// Thay đổi ảnh đại diện khi lưu hồ sơ.
sealed class PhotoChange {
  const PhotoChange();
}

final class KeepPhoto extends PhotoChange {
  const KeepPhoto();
}

final class RemovePhoto extends PhotoChange {
  const RemovePhoto();
}

final class ReplacePhoto extends PhotoChange {
  const ReplacePhoto(this.bytes);

  final Uint8List bytes;
}

/// Tính tuổi hiển thị dễ đọc ("8 tuổi" hoặc "5 tháng tuổi").
String childAgeText(DateTime birthDate, [DateTime? now]) {
  final today = now ?? DateTime.now();
  var years = today.year - birthDate.year;
  if (today.month < birthDate.month ||
      (today.month == birthDate.month && today.day < birthDate.day)) {
    years--;
  }
  if (years >= 1) return '$years tuổi';

  var months = (today.year - birthDate.year) * 12 + (today.month - birthDate.month);
  if (today.day < birthDate.day) months--;
  if (months <= 0) return 'Dưới 1 tháng tuổi';
  return '$months tháng tuổi';
}

/// Định dạng yyyy-MM-dd để lưu Firestore (không phụ thuộc múi giờ).
String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Định dạng dd/MM/yyyy để hiển thị tiếng Việt.
String formatVietnameseDate(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  final y = date.year.toString().padLeft(4, '0');
  return '$d/$m/$y';
}
