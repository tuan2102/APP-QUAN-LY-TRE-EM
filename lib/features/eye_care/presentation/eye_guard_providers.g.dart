// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'eye_guard_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Bước 12 - Bảo vệ mắt: chỉ chạy khi app đang mở trên màn hình (package camera không chạy nền).
/// Mỗi lần đo: mở camera trước, lấy 1 khung hình, ML Kit tìm khuôn mặt NGAY TRÊN MÁY, đóng camera.
/// Không lưu, không gửi ảnh; chỉ đếm số lần nhắc để bố mẹ xem trong thống kê.

@ProviderFor(EyeGuard)
final eyeGuardProvider = EyeGuardProvider._();

/// Bước 12 - Bảo vệ mắt: chỉ chạy khi app đang mở trên màn hình (package camera không chạy nền).
/// Mỗi lần đo: mở camera trước, lấy 1 khung hình, ML Kit tìm khuôn mặt NGAY TRÊN MÁY, đóng camera.
/// Không lưu, không gửi ảnh; chỉ đếm số lần nhắc để bố mẹ xem trong thống kê.
final class EyeGuardProvider
    extends $NotifierProvider<EyeGuard, EyeGuardStatus> {
  /// Bước 12 - Bảo vệ mắt: chỉ chạy khi app đang mở trên màn hình (package camera không chạy nền).
  /// Mỗi lần đo: mở camera trước, lấy 1 khung hình, ML Kit tìm khuôn mặt NGAY TRÊN MÁY, đóng camera.
  /// Không lưu, không gửi ảnh; chỉ đếm số lần nhắc để bố mẹ xem trong thống kê.
  EyeGuardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eyeGuardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eyeGuardHash();

  @$internal
  @override
  EyeGuard create() => EyeGuard();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EyeGuardStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EyeGuardStatus>(value),
    );
  }
}

String _$eyeGuardHash() => r'7b2d8bd863b541e4a3c75270917ea0ae94cd985b';

/// Bước 12 - Bảo vệ mắt: chỉ chạy khi app đang mở trên màn hình (package camera không chạy nền).
/// Mỗi lần đo: mở camera trước, lấy 1 khung hình, ML Kit tìm khuôn mặt NGAY TRÊN MÁY, đóng camera.
/// Không lưu, không gửi ảnh; chỉ đếm số lần nhắc để bố mẹ xem trong thống kê.

abstract class _$EyeGuard extends $Notifier<EyeGuardStatus> {
  EyeGuardStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EyeGuardStatus, EyeGuardStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EyeGuardStatus, EyeGuardStatus>,
              EyeGuardStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
