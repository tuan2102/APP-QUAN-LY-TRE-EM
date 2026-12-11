// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceRepository)
final deviceRepositoryProvider = DeviceRepositoryProvider._();

final class DeviceRepositoryProvider
    extends
        $FunctionalProvider<
          DeviceRepository,
          DeviceRepository,
          DeviceRepository
        >
    with $Provider<DeviceRepository> {
  DeviceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceRepositoryHash();

  @$internal
  @override
  $ProviderElement<DeviceRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceRepository create(Ref ref) {
    return deviceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceRepository>(value),
    );
  }
}

String _$deviceRepositoryHash() => r'1293d892141a65012fe0d73a519cc78644107eac';

@ProviderFor(childDevices)
final childDevicesProvider = ChildDevicesFamily._();

final class ChildDevicesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChildDevice>>,
          List<ChildDevice>,
          Stream<List<ChildDevice>>
        >
    with
        $FutureModifier<List<ChildDevice>>,
        $StreamProvider<List<ChildDevice>> {
  ChildDevicesProvider._({
    required ChildDevicesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childDevicesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childDevicesHash();

  @override
  String toString() {
    return r'childDevicesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChildDevice>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChildDevice>> create(Ref ref) {
    final argument = this.argument as String;
    return childDevices(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildDevicesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childDevicesHash() => r'142d8706ef869c3dba42889f603ce0fc7450dcf1';

final class ChildDevicesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ChildDevice>>, String> {
  ChildDevicesFamily._()
    : super(
        retry: null,
        name: r'childDevicesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChildDevicesProvider call(String childId) =>
      ChildDevicesProvider._(argument: childId, from: this);

  @override
  String toString() => r'childDevicesProvider';
}
