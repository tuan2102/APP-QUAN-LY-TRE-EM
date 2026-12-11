// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usage_stats_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(usageStatsRepository)
final usageStatsRepositoryProvider = UsageStatsRepositoryProvider._();

final class UsageStatsRepositoryProvider
    extends
        $FunctionalProvider<
          UsageStatsRepository,
          UsageStatsRepository,
          UsageStatsRepository
        >
    with $Provider<UsageStatsRepository> {
  UsageStatsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usageStatsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usageStatsRepositoryHash();

  @$internal
  @override
  $ProviderElement<UsageStatsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UsageStatsRepository create(Ref ref) {
    return usageStatsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UsageStatsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UsageStatsRepository>(value),
    );
  }
}

String _$usageStatsRepositoryHash() =>
    r'8c20548cd547af948b97dd1375e06676fcba4ca3';

/// Tổng hợp thống kê của một trẻ trong một kỳ, tự cập nhật khi máy trẻ gửi số liệu mới.
/// Áp dụng nhóm ứng dụng bố mẹ đã sửa tay (Bước 10).

@ProviderFor(usageSummary)
final usageSummaryProvider = UsageSummaryFamily._();

/// Tổng hợp thống kê của một trẻ trong một kỳ, tự cập nhật khi máy trẻ gửi số liệu mới.
/// Áp dụng nhóm ứng dụng bố mẹ đã sửa tay (Bước 10).

final class UsageSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<UsageSummary>,
          UsageSummary,
          Stream<UsageSummary>
        >
    with $FutureModifier<UsageSummary>, $StreamProvider<UsageSummary> {
  /// Tổng hợp thống kê của một trẻ trong một kỳ, tự cập nhật khi máy trẻ gửi số liệu mới.
  /// Áp dụng nhóm ứng dụng bố mẹ đã sửa tay (Bước 10).
  UsageSummaryProvider._({
    required UsageSummaryFamily super.from,
    required (String, StatsWindow) super.argument,
  }) : super(
         retry: null,
         name: r'usageSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$usageSummaryHash();

  @override
  String toString() {
    return r'usageSummaryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<UsageSummary> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<UsageSummary> create(Ref ref) {
    final argument = this.argument as (String, StatsWindow);
    return usageSummary(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is UsageSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$usageSummaryHash() => r'7e4c95edac9ea1b16ce80af6ed2fe1270414b59e';

/// Tổng hợp thống kê của một trẻ trong một kỳ, tự cập nhật khi máy trẻ gửi số liệu mới.
/// Áp dụng nhóm ứng dụng bố mẹ đã sửa tay (Bước 10).

final class UsageSummaryFamily extends $Family
    with
        $FunctionalFamilyOverride<Stream<UsageSummary>, (String, StatsWindow)> {
  UsageSummaryFamily._()
    : super(
        retry: null,
        name: r'usageSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Tổng hợp thống kê của một trẻ trong một kỳ, tự cập nhật khi máy trẻ gửi số liệu mới.
  /// Áp dụng nhóm ứng dụng bố mẹ đã sửa tay (Bước 10).

  UsageSummaryProvider call(String childId, StatsWindow window) =>
      UsageSummaryProvider._(argument: (childId, window), from: this);

  @override
  String toString() => r'usageSummaryProvider';
}
