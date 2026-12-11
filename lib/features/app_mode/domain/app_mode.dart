/// Chế độ của app trên máy này, chọn ở lần mở đầu tiên.
enum AppMode {
  /// Máy của phụ huynh: đăng nhập tài khoản, quản lý hồ sơ con, đặt luật, xem thống kê.
  parent,

  /// Máy của trẻ: không cần đăng ký, chạy nền để áp dụng luật của phụ huynh.
  child;

  /// Đọc từ chuỗi đã lưu; chuỗi lạ hoặc null -> null (coi như chưa chọn).
  static AppMode? fromName(String? name) {
    for (final mode in values) {
      if (mode.name == name) return mode;
    }
    return null;
  }
}
