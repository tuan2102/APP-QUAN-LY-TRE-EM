// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_mode_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Trạng thái "chế độ hiện tại" của cả app (null = chưa chọn).
/// Router lắng nghe provider này: đổi chế độ -> tự chuyển sang màn hình tương ứng.

@ProviderFor(AppModeController)
final appModeControllerProvider = AppModeControllerProvider._();

/// Trạng thái "chế độ hiện tại" của cả app (null = chưa chọn).
/// Router lắng nghe provider này: đổi chế độ -> tự chuyển sang màn hình tương ứng.
final class AppModeControllerProvider
    extends $NotifierProvider<AppModeController, AppMode?> {
  /// Trạng thái "chế độ hiện tại" của cả app (null = chưa chọn).
  /// Router lắng nghe provider này: đổi chế độ -> tự chuyển sang màn hình tương ứng.
  AppModeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appModeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appModeControllerHash();

  @$internal
  @override
  AppModeController create() => AppModeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppMode? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppMode?>(value),
    );
  }
}

String _$appModeControllerHash() => r'74c8a526f3a8d8dbc4075e0abfb5b3d6a8389719';

/// Trạng thái "chế độ hiện tại" của cả app (null = chưa chọn).
/// Router lắng nghe provider này: đổi chế độ -> tự chuyển sang màn hình tương ứng.

abstract class _$AppModeController extends $Notifier<AppMode?> {
  AppMode? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppMode?, AppMode?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppMode?, AppMode?>,
              AppMode?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
