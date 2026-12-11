// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Máy đã cấp quyền "Truy cập dữ liệu sử dụng" chưa. Tự kiểm tra lại mỗi khi app quay về
/// từ nền (ví dụ trẻ vừa bật quyền trong Cài đặt rồi bấm Quay lại).

@ProviderFor(usagePermission)
final usagePermissionProvider = UsagePermissionProvider._();

/// Máy đã cấp quyền "Truy cập dữ liệu sử dụng" chưa. Tự kiểm tra lại mỗi khi app quay về
/// từ nền (ví dụ trẻ vừa bật quyền trong Cài đặt rồi bấm Quay lại).

final class UsagePermissionProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Máy đã cấp quyền "Truy cập dữ liệu sử dụng" chưa. Tự kiểm tra lại mỗi khi app quay về
  /// từ nền (ví dụ trẻ vừa bật quyền trong Cài đặt rồi bấm Quay lại).
  UsagePermissionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usagePermissionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usagePermissionHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return usagePermission(ref);
  }
}

String _$usagePermissionHash() => r'9f552c78939c78ac78a11e392ad3a020991364a9';

/// Thời gian dùng máy hôm nay (đọc từ drift, tự cập nhật).

@ProviderFor(todayUsage)
final todayUsageProvider = TodayUsageProvider._();

/// Thời gian dùng máy hôm nay (đọc từ drift, tự cập nhật).

final class TodayUsageProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyUsage?>,
          DailyUsage?,
          Stream<DailyUsage?>
        >
    with $FutureModifier<DailyUsage?>, $StreamProvider<DailyUsage?> {
  /// Thời gian dùng máy hôm nay (đọc từ drift, tự cập nhật).
  TodayUsageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayUsageProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayUsageHash();

  @$internal
  @override
  $StreamProviderElement<DailyUsage?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<DailyUsage?> create(Ref ref) {
    return todayUsage(ref);
  }
}

String _$todayUsageHash() => r'78c3bf6d55c912fce5c6a694883552128e31925c';

/// Phiên thu thập thời gian sử dụng trên máy trẻ, chạy khi trang chính Trẻ em đang mở
/// và máy đã liên kết + đã cấp quyền:
/// - Bật dịch vụ bảo vệ (Foreground Service) và tác vụ nền 15 phút/lần.
/// - Thu thập mỗi phút, đồng bộ Firestore khi mở app, mỗi 15 phút và khi quay lại app.

@ProviderFor(childUsageSession)
final childUsageSessionProvider = ChildUsageSessionProvider._();

/// Phiên thu thập thời gian sử dụng trên máy trẻ, chạy khi trang chính Trẻ em đang mở
/// và máy đã liên kết + đã cấp quyền:
/// - Bật dịch vụ bảo vệ (Foreground Service) và tác vụ nền 15 phút/lần.
/// - Thu thập mỗi phút, đồng bộ Firestore khi mở app, mỗi 15 phút và khi quay lại app.

final class ChildUsageSessionProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Phiên thu thập thời gian sử dụng trên máy trẻ, chạy khi trang chính Trẻ em đang mở
  /// và máy đã liên kết + đã cấp quyền:
  /// - Bật dịch vụ bảo vệ (Foreground Service) và tác vụ nền 15 phút/lần.
  /// - Thu thập mỗi phút, đồng bộ Firestore khi mở app, mỗi 15 phút và khi quay lại app.
  ChildUsageSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childUsageSessionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childUsageSessionHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return childUsageSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$childUsageSessionHash() => r'a5796efae150f9d770aff8cf6b86e03ffea695bb';
