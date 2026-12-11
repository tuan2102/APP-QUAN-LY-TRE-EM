// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_link_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceLinkRepository)
final deviceLinkRepositoryProvider = DeviceLinkRepositoryProvider._();

final class DeviceLinkRepositoryProvider
    extends
        $FunctionalProvider<
          DeviceLinkRepository,
          DeviceLinkRepository,
          DeviceLinkRepository
        >
    with $Provider<DeviceLinkRepository> {
  DeviceLinkRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLinkRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLinkRepositoryHash();

  @$internal
  @override
  $ProviderElement<DeviceLinkRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeviceLinkRepository create(Ref ref) {
    return deviceLinkRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceLinkRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceLinkRepository>(value),
    );
  }
}

String _$deviceLinkRepositoryHash() =>
    r'10ad5dfc6fd176542d7229268da7d2c225e006a7';

@ProviderFor(linkedChild)
final linkedChildProvider = LinkedChildProvider._();

final class LinkedChildProvider
    extends
        $FunctionalProvider<
          AsyncValue<LinkedChild?>,
          LinkedChild?,
          Stream<LinkedChild?>
        >
    with $FutureModifier<LinkedChild?>, $StreamProvider<LinkedChild?> {
  LinkedChildProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkedChildProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkedChildHash();

  @$internal
  @override
  $StreamProviderElement<LinkedChild?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LinkedChild?> create(Ref ref) {
    return linkedChild(ref);
  }
}

String _$linkedChildHash() => r'd81aa7beaa159e92bdf1fa46a2be5a437061a6ee';
