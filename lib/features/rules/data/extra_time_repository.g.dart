// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extra_time_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(extraTimeRepository)
final extraTimeRepositoryProvider = ExtraTimeRepositoryProvider._();

final class ExtraTimeRepositoryProvider
    extends
        $FunctionalProvider<
          ExtraTimeRepository,
          ExtraTimeRepository,
          ExtraTimeRepository
        >
    with $Provider<ExtraTimeRepository> {
  ExtraTimeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'extraTimeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$extraTimeRepositoryHash();

  @$internal
  @override
  $ProviderElement<ExtraTimeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExtraTimeRepository create(Ref ref) {
    return extraTimeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExtraTimeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExtraTimeRepository>(value),
    );
  }
}

String _$extraTimeRepositoryHash() =>
    r'bffed48bca56048ac5ebd21673204d6b69b76245';

/// Phụ huynh: yêu cầu gần đây của một trẻ.

@ProviderFor(recentRequests)
final recentRequestsProvider = RecentRequestsFamily._();

/// Phụ huynh: yêu cầu gần đây của một trẻ.

final class RecentRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExtraTimeRequest>>,
          List<ExtraTimeRequest>,
          Stream<List<ExtraTimeRequest>>
        >
    with
        $FutureModifier<List<ExtraTimeRequest>>,
        $StreamProvider<List<ExtraTimeRequest>> {
  /// Phụ huynh: yêu cầu gần đây của một trẻ.
  RecentRequestsProvider._({
    required RecentRequestsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recentRequestsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recentRequestsHash();

  @override
  String toString() {
    return r'recentRequestsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ExtraTimeRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ExtraTimeRequest>> create(Ref ref) {
    final argument = this.argument as String;
    return recentRequests(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecentRequestsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recentRequestsHash() => r'93e2fd7f1681841b5bb4f2cd06930ce9bb048208';

/// Phụ huynh: yêu cầu gần đây của một trẻ.

final class RecentRequestsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ExtraTimeRequest>>, String> {
  RecentRequestsFamily._()
    : super(
        retry: null,
        name: r'recentRequestsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Phụ huynh: yêu cầu gần đây của một trẻ.

  RecentRequestsProvider call(String childId) =>
      RecentRequestsProvider._(argument: childId, from: this);

  @override
  String toString() => r'recentRequestsProvider';
}

/// Phụ huynh: số yêu cầu đang chờ của một trẻ (hiện huy hiệu).

@ProviderFor(pendingRequests)
final pendingRequestsProvider = PendingRequestsFamily._();

/// Phụ huynh: số yêu cầu đang chờ của một trẻ (hiện huy hiệu).

final class PendingRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExtraTimeRequest>>,
          List<ExtraTimeRequest>,
          Stream<List<ExtraTimeRequest>>
        >
    with
        $FutureModifier<List<ExtraTimeRequest>>,
        $StreamProvider<List<ExtraTimeRequest>> {
  /// Phụ huynh: số yêu cầu đang chờ của một trẻ (hiện huy hiệu).
  PendingRequestsProvider._({
    required PendingRequestsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pendingRequestsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pendingRequestsHash();

  @override
  String toString() {
    return r'pendingRequestsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ExtraTimeRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ExtraTimeRequest>> create(Ref ref) {
    final argument = this.argument as String;
    return pendingRequests(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PendingRequestsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pendingRequestsHash() => r'df91084899eda4c6d475a04f078a689a7d0aabb8';

/// Phụ huynh: số yêu cầu đang chờ của một trẻ (hiện huy hiệu).

final class PendingRequestsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ExtraTimeRequest>>, String> {
  PendingRequestsFamily._()
    : super(
        retry: null,
        name: r'pendingRequestsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Phụ huynh: số yêu cầu đang chờ của một trẻ (hiện huy hiệu).

  PendingRequestsProvider call(String childId) =>
      PendingRequestsProvider._(argument: childId, from: this);

  @override
  String toString() => r'pendingRequestsProvider';
}
