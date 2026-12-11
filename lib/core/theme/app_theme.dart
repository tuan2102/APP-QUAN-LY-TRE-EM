import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Giao diện Material 3 cho 2 chế độ.
///
/// - Phụ huynh: xanh dương, gọn gàng, chuyên nghiệp; theo chế độ sáng/tối của máy.
/// - Trẻ em: cam tươi sáng, chữ và nút to hơn, bo góc nhiều; luôn dùng nền sáng.
///
/// Màu được sinh tự động từ 1 "màu gốc" (seed) theo chuẩn Material 3, nên mọi thành phần
/// (nút, thẻ, ô nhập...) tự phối màu hài hòa.
abstract final class AppTheme {
  static const parentSeed = Color(0xFF1E5AA8);
  static const childSeed = Color(0xFFFF8A00);

  static ThemeData parent(Brightness brightness) => _build(
    scheme: ColorScheme.fromSeed(seedColor: parentSeed, brightness: brightness),
    isChild: false,
  );

  static ThemeData child() => _build(
    scheme: ColorScheme.fromSeed(
      seedColor: childSeed,
      // vibrant: màu rực rỡ hơn, hợp với trẻ em
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    ),
    isChild: true,
  );

  static ThemeData _build({required ColorScheme scheme, required bool isChild}) {
    final base = ThemeData(colorScheme: scheme);
    final radius = isChild ? 24.0 : 16.0;
    final buttonHeight = isChild ? 60.0 : 52.0;

    // ThemeData.textTheme chỉ có màu, cỡ chữ nằm riêng trong typography -> gộp lại để có cỡ chữ
    // (cần cho bước phóng to chữ của chế độ Trẻ em bên dưới).
    final sizedTextTheme = base.typography.englishLike.merge(base.textTheme);
    // Be Vietnam Pro: font của người Việt thiết kế, hiển thị dấu tiếng Việt rất rõ
    var textTheme = GoogleFonts.beVietnamProTextTheme(sizedTextTheme);
    if (isChild) textTheme = textTheme.apply(fontSizeFactor: 1.1);

    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    final buttonTextStyle = textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600);

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(buttonHeight),
          shape: buttonShape,
          textStyle: buttonTextStyle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size.fromHeight(buttonHeight),
          shape: buttonShape,
          textStyle: buttonTextStyle,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius + 4)),
      ),
    );
  }
}
