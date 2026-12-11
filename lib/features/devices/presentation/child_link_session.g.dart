// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_link_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Phiên liên kết của máy con, chạy khi trang chính chế độ Trẻ em đang mở:
/// - Báo online ngay khi mở, mỗi 5 phút, và mỗi lần app quay lại từ nền.
/// - Theo dõi tài liệu thiết bị: bố mẹ bấm "Gỡ liên kết" (xóa tài liệu) thì máy con
///   tự xóa liên kết lưu trong máy và quay về màn hình hướng dẫn quét mã.

@ProviderFor(childLinkSession)
final childLinkSessionProvider = ChildLinkSessionProvider._();

/// Phiên liên kết của máy con, chạy khi trang chính chế độ Trẻ em đang mở:
/// - Báo online ngay khi mở, mỗi 5 phút, và mỗi lần app quay lại từ nền.
/// - Theo dõi tài liệu thiết bị: bố mẹ bấm "Gỡ liên kết" (xóa tài liệu) thì máy con
///   tự xóa liên kết lưu trong máy và quay về màn hình hướng dẫn quét mã.

final class ChildLinkSessionProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Phiên liên kết của máy con, chạy khi trang chính chế độ Trẻ em đang mở:
  /// - Báo online ngay khi mở, mỗi 5 phút, và mỗi lần app quay lại từ nền.
  /// - Theo dõi tài liệu thiết bị: bố mẹ bấm "Gỡ liên kết" (xóa tài liệu) thì máy con
  ///   tự xóa liên kết lưu trong máy và quay về màn hình hướng dẫn quét mã.
  ChildLinkSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childLinkSessionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childLinkSessionHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return childLinkSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$childLinkSessionHash() => r'b76a0622f88eb2610192f4064a57d2d7c4ccd5c1';
