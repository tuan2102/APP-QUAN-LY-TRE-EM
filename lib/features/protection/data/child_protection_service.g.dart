// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_protection_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(childProtectionService)
final childProtectionServiceProvider = ChildProtectionServiceProvider._();

final class ChildProtectionServiceProvider
    extends
        $FunctionalProvider<
          ChildProtectionService,
          ChildProtectionService,
          ChildProtectionService
        >
    with $Provider<ChildProtectionService> {
  ChildProtectionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childProtectionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childProtectionServiceHash();

  @$internal
  @override
  $ProviderElement<ChildProtectionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChildProtectionService create(Ref ref) {
    return childProtectionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChildProtectionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChildProtectionService>(value),
    );
  }
}

String _$childProtectionServiceHash() =>
    r'5b91c7d1c569e2c2443a9ce79703775ab60c5a34';
