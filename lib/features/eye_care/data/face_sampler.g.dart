// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_sampler.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(faceSampler)
final faceSamplerProvider = FaceSamplerProvider._();

final class FaceSamplerProvider
    extends $FunctionalProvider<FaceSampler, FaceSampler, FaceSampler>
    with $Provider<FaceSampler> {
  FaceSamplerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faceSamplerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faceSamplerHash();

  @$internal
  @override
  $ProviderElement<FaceSampler> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FaceSampler create(Ref ref) {
    return faceSampler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FaceSampler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FaceSampler>(value),
    );
  }
}

String _$faceSamplerHash() => r'50d7b28b5fc5a3e70d311968d7958992e57cdb6a';
