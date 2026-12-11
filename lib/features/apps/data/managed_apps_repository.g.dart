// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'managed_apps_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(managedAppsRepository)
final managedAppsRepositoryProvider = ManagedAppsRepositoryProvider._();

final class ManagedAppsRepositoryProvider
    extends
        $FunctionalProvider<
          ManagedAppsRepository,
          ManagedAppsRepository,
          ManagedAppsRepository
        >
    with $Provider<ManagedAppsRepository> {
  ManagedAppsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'managedAppsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$managedAppsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ManagedAppsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ManagedAppsRepository create(Ref ref) {
    return managedAppsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ManagedAppsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ManagedAppsRepository>(value),
    );
  }
}

String _$managedAppsRepositoryHash() =>
    r'2f46441e6b06d8a3bbe3d56a22a81f84c26037d5';

/// Danh sách app của một trẻ (phía phụ huynh).

@ProviderFor(managedApps)
final managedAppsProvider = ManagedAppsFamily._();

/// Danh sách app của một trẻ (phía phụ huynh).

final class ManagedAppsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ManagedApp>>,
          List<ManagedApp>,
          Stream<List<ManagedApp>>
        >
    with $FutureModifier<List<ManagedApp>>, $StreamProvider<List<ManagedApp>> {
  /// Danh sách app của một trẻ (phía phụ huynh).
  ManagedAppsProvider._({
    required ManagedAppsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'managedAppsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$managedAppsHash();

  @override
  String toString() {
    return r'managedAppsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ManagedApp>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ManagedApp>> create(Ref ref) {
    final argument = this.argument as String;
    return managedApps(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ManagedAppsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$managedAppsHash() => r'01d1155051041883ec890deaed2dfdef1d604666';

/// Danh sách app của một trẻ (phía phụ huynh).

final class ManagedAppsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ManagedApp>>, String> {
  ManagedAppsFamily._()
    : super(
        retry: null,
        name: r'managedAppsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Danh sách app của một trẻ (phía phụ huynh).

  ManagedAppsProvider call(String childId) =>
      ManagedAppsProvider._(argument: childId, from: this);

  @override
  String toString() => r'managedAppsProvider';
}
