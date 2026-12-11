// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usage_native_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(usageNativeSource)
final usageNativeSourceProvider = UsageNativeSourceProvider._();

final class UsageNativeSourceProvider
    extends
        $FunctionalProvider<
          UsageNativeSource,
          UsageNativeSource,
          UsageNativeSource
        >
    with $Provider<UsageNativeSource> {
  UsageNativeSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usageNativeSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usageNativeSourceHash();

  @$internal
  @override
  $ProviderElement<UsageNativeSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UsageNativeSource create(Ref ref) {
    return usageNativeSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UsageNativeSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UsageNativeSource>(value),
    );
  }
}

String _$usageNativeSourceHash() => r'c4da62f3dd37b4af04bc452d60eed33e3034f07b';
