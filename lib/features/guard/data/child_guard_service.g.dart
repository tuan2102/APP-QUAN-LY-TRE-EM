// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_guard_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(childGuardService)
final childGuardServiceProvider = ChildGuardServiceProvider._();

final class ChildGuardServiceProvider
    extends
        $FunctionalProvider<
          ChildGuardService,
          ChildGuardService,
          ChildGuardService
        >
    with $Provider<ChildGuardService> {
  ChildGuardServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childGuardServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childGuardServiceHash();

  @$internal
  @override
  $ProviderElement<ChildGuardService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChildGuardService create(Ref ref) {
    return childGuardService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChildGuardService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChildGuardService>(value),
    );
  }
}

String _$childGuardServiceHash() => r'3eeba2c0c5b6e494fd0a92e7906ffaa7ec808494';
