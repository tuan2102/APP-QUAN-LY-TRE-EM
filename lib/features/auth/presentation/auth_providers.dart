import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/auth_repository.dart';
import '../domain/auth_user.dart';

part 'auth_providers.g.dart';

/// Theo dõi phiên đăng nhập hiện tại theo thời gian thực.
@Riverpod(keepAlive: true)
Stream<AuthUser?> authState(Ref ref) => ref.watch(authRepositoryProvider).watchAuthState();

/// Phụ huynh đã đăng nhập hợp lệ (không phải tài khoản ẩn danh của máy trẻ).
@Riverpod(keepAlive: true)
bool isParentSignedIn(Ref ref) {
  final asyncUser = ref.watch(authStateProvider);
  final user = asyncUser.when(
    data: (value) => value,
    loading: () => ref.read(authRepositoryProvider).currentUser,
    error: (_, _) => null,
  );
  return user != null && !user.isAnonymous;
}

/// Thông tin phụ huynh đang đăng nhập (null nếu chưa đăng nhập hoặc đang ở chế độ ẩn danh).
@Riverpod(keepAlive: true)
AuthUser? currentParentUser(Ref ref) {
  final asyncUser = ref.watch(authStateProvider);
  final user = asyncUser.when(
    data: (value) => value,
    loading: () => ref.read(authRepositoryProvider).currentUser,
    error: (_, _) => null,
  );
  if (user == null || user.isAnonymous) return null;
  return user;
}
