/// Tên thứ tiếng Việt (không cần nạp dữ liệu ngôn ngữ của intl).
String weekdayName(DateTime day) => switch (day.weekday) {
  DateTime.monday => 'Thứ Hai',
  DateTime.tuesday => 'Thứ Ba',
  DateTime.wednesday => 'Thứ Tư',
  DateTime.thursday => 'Thứ Năm',
  DateTime.friday => 'Thứ Sáu',
  DateTime.saturday => 'Thứ Bảy',
  _ => 'Chủ nhật',
};

/// "T2" ... "T7", "CN" cho chỗ hẹp như trục biểu đồ.
String weekdayShort(DateTime day) => switch (day.weekday) {
  DateTime.monday => 'T2',
  DateTime.tuesday => 'T3',
  DateTime.wednesday => 'T4',
  DateTime.thursday => 'T5',
  DateTime.friday => 'T6',
  DateTime.saturday => 'T7',
  _ => 'CN',
};

String _two(int n) => n.toString().padLeft(2, '0');

/// "11/12"
String dayMonthText(DateTime day) => '${_two(day.day)}/${_two(day.month)}';

/// "11/12/2026"
String fullDateText(DateTime day) => '${dayMonthText(day)}/${day.year}';

/// "21:30"
String clockText(int hour, int minute) => '${_two(hour)}:${_two(minute)}';

/// "T2" ... "CN" theo số thứ của [DateTime.weekday] (1 = Thứ Hai ... 7 = Chủ nhật).
String weekdayShortOf(int weekday) => weekday == DateTime.sunday ? 'CN' : 'T${weekday + 1}';

/// Tập ngày trong tuần -> chữ gọn: "Hằng ngày", "T2 - T6", "T7, CN", "T2, T4, T6".
String weekdaysText(Iterable<int> days) {
  final sorted = days.where((d) => d >= 1 && d <= 7).toSet().toList()..sort();
  if (sorted.isEmpty) return 'Chưa chọn ngày';
  if (sorted.length == 7) return 'Hằng ngày';
  final isRun = sorted.length >= 3 && sorted.last - sorted.first == sorted.length - 1;
  if (isRun) return '${weekdayShortOf(sorted.first)} - ${weekdayShortOf(sorted.last)}';
  return sorted.map(weekdayShortOf).join(', ');
}
