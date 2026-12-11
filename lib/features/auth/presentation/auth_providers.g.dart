// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Theo dõi phiên đăng nhập hiện tại theo thời gian thực.

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

/// Theo dõi phiên đăng nhập hiện tại theo thời gian thực.

final class AuthStateProvider
    extends
        $FunctionalProvider<AsyncValue<AuthUser?>, AuthUser?, Stream<AuthUser?>>
    with $FutureModifier<AuthUser?>, $StreamProvider<AuthUser?> {
  /// Theo dõi phiên đăng nhập hiện tại theo thời gian thực.
  AuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateHash();

  @$internal
  @override
  $StreamProviderElement<AuthUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthUser?> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'bd8df37af1389cc423fe4e4ff3f0100c13ea408a';

/// Phụ huynh đã đăng nhập hợp lệ (không phải tài khoản ẩn danh của máy trẻ).

@ProviderFor(isParentSignedIn)
final isParentSignedInProvider = IsParentSignedInProvider._();

/// Phụ huynh đã đăng nhập hợp lệ (không phải tài khoản ẩn danh của máy trẻ).

final class IsParentSignedInProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Phụ huynh đã đăng nhập hợp lệ (không phải tài khoản ẩn danh của máy trẻ).
  IsParentSignedInProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isParentSignedInProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isParentSignedInHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isParentSignedIn(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isParentSignedInHash() => r'a640258f471700c6b044586a30176864af755c5a';

/// Thông tin phụ huynh đang đăng nhập (null nếu chưa đăng nhập hoặc đang ở chế độ ẩn danh).

@ProviderFor(currentParentUser)
final currentParentUserProvider = CurrentParentUserProvider._();

/// Thông tin phụ huynh đang đăng nhập (null nếu chưa đăng nhập hoặc đang ở chế độ ẩn danh).

final class CurrentParentUserProvider
    extends $FunctionalProvider<AuthUser?, AuthUser?, AuthUser?>
    with $Provider<AuthUser?> {
  /// Thông tin phụ huynh đang đăng nhập (null nếu chưa đăng nhập hoặc đang ở chế độ ẩn danh).
  CurrentParentUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentParentUserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentParentUserHash();

  @$internal
  @override
  $ProviderElement<AuthUser?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthUser? create(Ref ref) {
    return currentParentUser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthUser? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthUser?>(value),
    );
  }
}

String _$currentParentUserHash() => r'82e464d0db990729b5995358e32cd8e158dac496';
