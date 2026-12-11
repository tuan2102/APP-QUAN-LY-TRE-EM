import 'child_profile.dart';

/// Kiểm tra dữ liệu hồ sơ trẻ trước khi lưu, khớp với `isValidChild()` trong `firestore.rules`.
abstract final class ChildProfileValidator {
  static const nameMaxLength = 30;
  static const maxAgeYears = 18;

  static final _multiSpace = RegExp(r'\s+');

  /// Bỏ khoảng trắng thừa: `"  Bé   Bin "` -> `"Bé Bin"`.
  static String normalizeName(String name) => name.trim().replaceAll(_multiSpace, ' ');

  static String? validateName(String name) {
    final normalized = normalizeName(name);
    if (normalized.isEmpty) return 'Vui lòng nhập tên của con';
    if (normalized.length > nameMaxLength) return 'Tên tối đa $nameMaxLength ký tự';
    return null;
  }

  static String? validateBirthDate(DateTime? birthDate, DateTime today) {
    if (birthDate == null) return 'Vui lòng chọn ngày sinh';
    final dateOnly = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final todayOnly = DateTime(today.year, today.month, today.day);
    if (dateOnly.isAfter(todayOnly)) return 'Ngày sinh không được ở tương lai';
    final earliest = earliestBirthDate(todayOnly);
    if (dateOnly.isBefore(earliest)) return 'Ứng dụng dành cho trẻ dưới $maxAgeYears tuổi';
    return null;
  }

  static String? validateGender(Gender? gender) {
    if (gender == null) return 'Vui lòng chọn giới tính';
    return null;
  }

  /// Ngày sinh sớm nhất được chọn (trẻ dưới 18 tuổi).
  static DateTime earliestBirthDate(DateTime today) =>
      DateTime(today.year - maxAgeYears, today.month, today.day + 1);
}
