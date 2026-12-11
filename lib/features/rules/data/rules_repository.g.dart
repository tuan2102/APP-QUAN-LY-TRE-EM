// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rules_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(rulesRepository)
final rulesRepositoryProvider = RulesRepositoryProvider._();

final class RulesRepositoryProvider
    extends
        $FunctionalProvider<RulesRepository, RulesRepository, RulesRepository>
    with $Provider<RulesRepository> {
  RulesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rulesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rulesRepositoryHash();

  @$internal
  @override
  $ProviderElement<RulesRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RulesRepository create(Ref ref) {
    return rulesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RulesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RulesRepository>(value),
    );
  }
}

String _$rulesRepositoryHash() => r'23a0e551eb88f08aa5d97aa054548b45f51ac08b';

/// Luật hiện tại của một trẻ (phía phụ huynh).

@ProviderFor(childRules)
final childRulesProvider = ChildRulesFamily._();

/// Luật hiện tại của một trẻ (phía phụ huynh).

final class ChildRulesProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChildRules>,
          ChildRules,
          Stream<ChildRules>
        >
    with $FutureModifier<ChildRules>, $StreamProvider<ChildRules> {
  /// Luật hiện tại của một trẻ (phía phụ huynh).
  ChildRulesProvider._({
    required ChildRulesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childRulesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childRulesHash();

  @override
  String toString() {
    return r'childRulesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ChildRules> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<ChildRules> create(Ref ref) {
    final argument = this.argument as String;
    return childRules(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildRulesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childRulesHash() => r'377d6b4c5d78550d2c4724120885ae20aa7f5da9';

/// Luật hiện tại của một trẻ (phía phụ huynh).

final class ChildRulesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ChildRules>, String> {
  ChildRulesFamily._()
    : super(
        retry: null,
        name: r'childRulesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Luật hiện tại của một trẻ (phía phụ huynh).

  ChildRulesProvider call(String childId) =>
      ChildRulesProvider._(argument: childId, from: this);

  @override
  String toString() => r'childRulesProvider';
}
