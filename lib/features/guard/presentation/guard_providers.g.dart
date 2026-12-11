// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guard_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Luật bố mẹ đặt, đọc từ bản lưu trên máy (drift) -> vẫn hiện khi mất mạng.

@ProviderFor(childGuardState)
final childGuardStateProvider = ChildGuardStateProvider._();

/// Luật bố mẹ đặt, đọc từ bản lưu trên máy (drift) -> vẫn hiện khi mất mạng.

final class ChildGuardStateProvider
    extends
        $FunctionalProvider<
          AsyncValue<GuardState>,
          GuardState,
          Stream<GuardState>
        >
    with $FutureModifier<GuardState>, $StreamProvider<GuardState> {
  /// Luật bố mẹ đặt, đọc từ bản lưu trên máy (drift) -> vẫn hiện khi mất mạng.
  ChildGuardStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childGuardStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childGuardStateHash();

  @$internal
  @override
  $StreamProviderElement<GuardState> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<GuardState> create(Ref ref) {
    return childGuardState(ref);
  }
}

String _$childGuardStateHash() => r'364b44e230bf60d9f0c06070a5451d5e783ccf95';

/// Hôm nay còn được dùng bao lâu (giới hạn + giờ được thêm), tính lại mỗi phút.

@ProviderFor(todayAllowance)
final todayAllowanceProvider = TodayAllowanceProvider._();

/// Hôm nay còn được dùng bao lâu (giới hạn + giờ được thêm), tính lại mỗi phút.

final class TodayAllowanceProvider
    extends $FunctionalProvider<TodayAllowance, TodayAllowance, TodayAllowance>
    with $Provider<TodayAllowance> {
  /// Hôm nay còn được dùng bao lâu (giới hạn + giờ được thêm), tính lại mỗi phút.
  TodayAllowanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayAllowanceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayAllowanceHash();

  @$internal
  @override
  $ProviderElement<TodayAllowance> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TodayAllowance create(Ref ref) {
    return todayAllowance(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TodayAllowance value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TodayAllowance>(value),
    );
  }
}

String _$todayAllowanceHash() => r'27d70360350a46a0a7a17467c26f831c173c347f';

/// Phiên "bảo vệ" trên máy trẻ khi app đang mở:
/// - Nghe luật, trạng thái app, yêu cầu xin thêm giờ hôm nay (realtime) -> drift -> Kotlin.
/// - Nghe sự kiện "cố mở app bị chặn"/"cài app mới" (EventChannel) -> gửi bố mẹ.
/// - Đồng bộ danh sách app đã cài.

@ProviderFor(childGuardSession)
final childGuardSessionProvider = ChildGuardSessionProvider._();

/// Phiên "bảo vệ" trên máy trẻ khi app đang mở:
/// - Nghe luật, trạng thái app, yêu cầu xin thêm giờ hôm nay (realtime) -> drift -> Kotlin.
/// - Nghe sự kiện "cố mở app bị chặn"/"cài app mới" (EventChannel) -> gửi bố mẹ.
/// - Đồng bộ danh sách app đã cài.

final class ChildGuardSessionProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Phiên "bảo vệ" trên máy trẻ khi app đang mở:
  /// - Nghe luật, trạng thái app, yêu cầu xin thêm giờ hôm nay (realtime) -> drift -> Kotlin.
  /// - Nghe sự kiện "cố mở app bị chặn"/"cài app mới" (EventChannel) -> gửi bố mẹ.
  /// - Đồng bộ danh sách app đã cài.
  ChildGuardSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childGuardSessionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childGuardSessionHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return childGuardSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$childGuardSessionHash() => r'77d077252ef8b2cd1b8c85f703d881d65c8196e5';

/// Việc native nhờ Dart làm khi app hiện lên (màn khóa bấm "Xin thêm thời gian",
/// thông báo nghỉ mắt 20-20-20). Kiểm tra lúc mở và mỗi lần quay lại app.

@ProviderFor(pendingActions)
final pendingActionsProvider = PendingActionsProvider._();

/// Việc native nhờ Dart làm khi app hiện lên (màn khóa bấm "Xin thêm thời gian",
/// thông báo nghỉ mắt 20-20-20). Kiểm tra lúc mở và mỗi lần quay lại app.

final class PendingActionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PendingAction>,
          PendingAction,
          Stream<PendingAction>
        >
    with $FutureModifier<PendingAction>, $StreamProvider<PendingAction> {
  /// Việc native nhờ Dart làm khi app hiện lên (màn khóa bấm "Xin thêm thời gian",
  /// thông báo nghỉ mắt 20-20-20). Kiểm tra lúc mở và mỗi lần quay lại app.
  PendingActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingActionsHash();

  @$internal
  @override
  $StreamProviderElement<PendingAction> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PendingAction> create(Ref ref) {
    return pendingActions(ref);
  }
}

String _$pendingActionsHash() => r'797c7c7a10288a33fec8138d5eb4caaf512e80bd';
