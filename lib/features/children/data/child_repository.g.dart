// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(childRepository)
final childRepositoryProvider = ChildRepositoryProvider._();

final class ChildRepositoryProvider
    extends
        $FunctionalProvider<ChildRepository, ChildRepository, ChildRepository>
    with $Provider<ChildRepository> {
  ChildRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChildRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChildRepository create(Ref ref) {
    return childRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChildRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChildRepository>(value),
    );
  }
}

String _$childRepositoryHash() => r'06e3018044c9030513320a01a368450f2fd19b67';

@ProviderFor(childrenList)
final childrenListProvider = ChildrenListProvider._();

final class ChildrenListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChildProfile>>,
          List<ChildProfile>,
          Stream<List<ChildProfile>>
        >
    with
        $FutureModifier<List<ChildProfile>>,
        $StreamProvider<List<ChildProfile>> {
  ChildrenListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'childrenListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$childrenListHash();

  @$internal
  @override
  $StreamProviderElement<List<ChildProfile>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChildProfile>> create(Ref ref) {
    return childrenList(ref);
  }
}

String _$childrenListHash() => r'bcb4402399c6280042dba81d06133fa6ec924e84';

@ProviderFor(childDetail)
final childDetailProvider = ChildDetailFamily._();

final class ChildDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChildProfile?>,
          ChildProfile?,
          Stream<ChildProfile?>
        >
    with $FutureModifier<ChildProfile?>, $StreamProvider<ChildProfile?> {
  ChildDetailProvider._({
    required ChildDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childDetailHash();

  @override
  String toString() {
    return r'childDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ChildProfile?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ChildProfile?> create(Ref ref) {
    final argument = this.argument as String;
    return childDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childDetailHash() => r'65e8557f0af61968cdd605967a84be591a6de455';

final class ChildDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ChildProfile?>, String> {
  ChildDetailFamily._()
    : super(
        retry: null,
        name: r'childDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChildDetailProvider call(String childId) =>
      ChildDetailProvider._(argument: childId, from: this);

  @override
  String toString() => r'childDetailProvider';
}
