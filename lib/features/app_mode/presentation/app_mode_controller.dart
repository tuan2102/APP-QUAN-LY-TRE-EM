import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/app_mode_repository.dart';
import '../domain/app_mode.dart';

part 'app_mode_controller.g.dart';

/// Trạng thái "chế độ hiện tại" của cả app (null = chưa chọn).
/// Router lắng nghe provider này: đổi chế độ -> tự chuyển sang màn hình tương ứng.
@Riverpod(keepAlive: true)
class AppModeController extends _$AppModeController {
  @override
  AppMode? build() => ref.watch(appModeRepositoryProvider).read();

  /// Lưu chế độ rồi mới đổi trạng thái (tắt app ngay sau đó vẫn nhớ lựa chọn).
  Future<void> select(AppMode mode) async {
    await ref.read(appModeRepositoryProvider).save(mode);
    state = mode;
  }

  /// Quay về màn hình chọn chế độ. Tạm thời để thử nghiệm; Bước 14 sẽ yêu cầu mã PIN phụ huynh.
  Future<void> reset() async {
    await ref.read(appModeRepositoryProvider).clear();
    state = null;
  }
}
