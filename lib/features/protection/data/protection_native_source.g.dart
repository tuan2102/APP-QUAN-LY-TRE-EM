// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'protection_native_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(protectionNativeSource)
final protectionNativeSourceProvider = ProtectionNativeSourceProvider._();

final class ProtectionNativeSourceProvider
    extends
        $FunctionalProvider<
          ProtectionNativeSource,
          ProtectionNativeSource,
          ProtectionNativeSource
        >
    with $Provider<ProtectionNativeSource> {
  ProtectionNativeSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'protectionNativeSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$protectionNativeSourceHash();

  @$internal
  @override
  $ProviderElement<ProtectionNativeSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProtectionNativeSource create(Ref ref) {
    return protectionNativeSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProtectionNativeSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProtectionNativeSource>(value),
    );
  }
}

String _$protectionNativeSourceHash() =>
    r'2b40170d830941c8518aad36808f5d6232e4d029';
