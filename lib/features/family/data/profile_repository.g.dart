// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(profileRepository)
final profileRepositoryProvider = ProfileRepositoryProvider._();

final class ProfileRepositoryProvider
    extends
        $FunctionalProvider<
          ProfileRepository,
          ProfileRepository,
          ProfileRepository
        >
    with $Provider<ProfileRepository> {
  ProfileRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProfileRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProfileRepository create(Ref ref) {
    return profileRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileRepository>(value),
    );
  }
}

String _$profileRepositoryHash() => r'9333224172a4409b8d26758d88f2f32a59787f75';

@ProviderFor(parentProfile)
final parentProfileProvider = ParentProfileFamily._();

final class ParentProfileProvider
    extends
        $FunctionalProvider<
          AsyncValue<ParentProfile?>,
          ParentProfile?,
          Stream<ParentProfile?>
        >
    with $FutureModifier<ParentProfile?>, $StreamProvider<ParentProfile?> {
  ParentProfileProvider._({
    required ParentProfileFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'parentProfileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$parentProfileHash();

  @override
  String toString() {
    return r'parentProfileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ParentProfile?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ParentProfile?> create(Ref ref) {
    final argument = this.argument as String;
    return parentProfile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ParentProfileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$parentProfileHash() => r'e8bb5f527c4b99319283b5f1d0ff20eb3797ebf4';

final class ParentProfileFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ParentProfile?>, String> {
  ParentProfileFamily._()
    : super(
        retry: null,
        name: r'parentProfileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ParentProfileProvider call(String uid) =>
      ParentProfileProvider._(argument: uid, from: this);

  @override
  String toString() => r'parentProfileProvider';
}
