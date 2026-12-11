// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alerts_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(alertsRepository)
final alertsRepositoryProvider = AlertsRepositoryProvider._();

final class AlertsRepositoryProvider
    extends
        $FunctionalProvider<
          AlertsRepository,
          AlertsRepository,
          AlertsRepository
        >
    with $Provider<AlertsRepository> {
  AlertsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alertsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alertsRepositoryHash();

  @$internal
  @override
  $ProviderElement<AlertsRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AlertsRepository create(Ref ref) {
    return alertsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AlertsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AlertsRepository>(value),
    );
  }
}

String _$alertsRepositoryHash() => r'cc0ef1db92b284dd6323cc8ef0a43b21d8f7c9ab';

@ProviderFor(childAlerts)
final childAlertsProvider = ChildAlertsFamily._();

final class ChildAlertsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChildAlert>>,
          List<ChildAlert>,
          Stream<List<ChildAlert>>
        >
    with $FutureModifier<List<ChildAlert>>, $StreamProvider<List<ChildAlert>> {
  ChildAlertsProvider._({
    required ChildAlertsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childAlertsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childAlertsHash();

  @override
  String toString() {
    return r'childAlertsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChildAlert>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChildAlert>> create(Ref ref) {
    final argument = this.argument as String;
    return childAlerts(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildAlertsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childAlertsHash() => r'b6773ada29f414af9cb14f155ea2edf6be51e655';

final class ChildAlertsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ChildAlert>>, String> {
  ChildAlertsFamily._()
    : super(
        retry: null,
        name: r'childAlertsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChildAlertsProvider call(String childId) =>
      ChildAlertsProvider._(argument: childId, from: this);

  @override
  String toString() => r'childAlertsProvider';
}

@ProviderFor(unreadAlerts)
final unreadAlertsProvider = UnreadAlertsFamily._();

final class UnreadAlertsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChildAlert>>,
          List<ChildAlert>,
          Stream<List<ChildAlert>>
        >
    with $FutureModifier<List<ChildAlert>>, $StreamProvider<List<ChildAlert>> {
  UnreadAlertsProvider._({
    required UnreadAlertsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'unreadAlertsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unreadAlertsHash();

  @override
  String toString() {
    return r'unreadAlertsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChildAlert>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChildAlert>> create(Ref ref) {
    final argument = this.argument as String;
    return unreadAlerts(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UnreadAlertsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unreadAlertsHash() => r'601725145217d8b2b3f43917c74bbf55c1591a63';

final class UnreadAlertsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ChildAlert>>, String> {
  UnreadAlertsFamily._()
    : super(
        retry: null,
        name: r'unreadAlertsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  UnreadAlertsProvider call(String childId) =>
      UnreadAlertsProvider._(argument: childId, from: this);

  @override
  String toString() => r'unreadAlertsProvider';
}
