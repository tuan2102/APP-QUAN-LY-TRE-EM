// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guard_native_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(guardNativeSource)
final guardNativeSourceProvider = GuardNativeSourceProvider._();

final class GuardNativeSourceProvider
    extends
        $FunctionalProvider<
          GuardNativeSource,
          GuardNativeSource,
          GuardNativeSource
        >
    with $Provider<GuardNativeSource> {
  GuardNativeSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guardNativeSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guardNativeSourceHash();

  @$internal
  @override
  $ProviderElement<GuardNativeSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GuardNativeSource create(Ref ref) {
    return guardNativeSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GuardNativeSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GuardNativeSource>(value),
    );
  }
}

String _$guardNativeSourceHash() => r'43d1ad15408fd2859b07c906c3cff0c12e358683';
