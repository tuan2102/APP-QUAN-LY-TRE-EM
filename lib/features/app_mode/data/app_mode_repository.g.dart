// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_mode_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appModeRepository)
final appModeRepositoryProvider = AppModeRepositoryProvider._();

final class AppModeRepositoryProvider
    extends
        $FunctionalProvider<
          AppModeRepository,
          AppModeRepository,
          AppModeRepository
        >
    with $Provider<AppModeRepository> {
  AppModeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appModeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appModeRepositoryHash();

  @$internal
  @override
  $ProviderElement<AppModeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AppModeRepository create(Ref ref) {
    return appModeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppModeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppModeRepository>(value),
    );
  }
}

String _$appModeRepositoryHash() => r'3711f76828e8016802832d83b54971d36475e5e3';
