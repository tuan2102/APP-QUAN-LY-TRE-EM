import 'package:material_ui/material_ui.dart';

import '../domain/app_usage.dart';

/// Màu dùng cho biểu đồ.
///
/// 8 màu phân loại theo thứ tự cố định, đã kiểm tra phân biệt được với người mù màu
/// (ΔE CVD ≥ 8 cho các cặp kề nhau), có bộ riêng cho nền sáng và nền tối.
/// Mỗi nhóm ứng dụng luôn mang đúng một màu (màu đi theo nhóm, không theo thứ hạng).
abstract final class ChartPalette {
  static const _light = [
    Color(0xFF257DE0), // xanh dương
    Color(0xFFF47230), // cam
    Color(0xFF00B894), // xanh ngọc
    Color(0xFFF2A600), // vàng
    Color(0xFFEE7FAC), // hồng
    Color(0xFF008A17), // xanh lá
    Color(0xFF6A4CE2), // tím
    Color(0xFFEC4647), // đỏ
  ];

  static const _dark = [
    Color(0xFF338CED),
    Color(0xFFE76624),
    Color(0xFF00A888),
    Color(0xFFD28E05),
    Color(0xFFE24D8B),
    Color(0xFF0AAC23),
    Color(0xFF9887EF),
    Color(0xFFEB6263),
  ];

  /// Thứ tự nhóm = thứ tự màu (và thứ tự các khối trên thanh tỉ lệ).
  static const categoryOrder = [
    AppCategory.study,
    AppCategory.game,
    AppCategory.entertainment,
    AppCategory.social,
    AppCategory.other,
  ];

  static Color category(AppCategory category, Brightness brightness) {
    if (category == AppCategory.other) return other(brightness);
    final colors = brightness == Brightness.dark ? _dark : _light;
    return colors[categoryOrder.indexOf(category)];
  }

  /// "Khác": xám trung tính, không tranh màu với các nhóm chính.
  static Color other(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFF6B6B6B) : const Color(0xFF8A8A8A);

  /// Chữ đặt bên trong khối màu: trắng, riêng nền vàng (sáng) dùng gần đen cho dễ đọc.
  static Color labelOn(AppCategory category, Brightness brightness) =>
      category == AppCategory.social && brightness == Brightness.light
      ? const Color(0xFF0B0B0B)
      : Colors.white;
}
