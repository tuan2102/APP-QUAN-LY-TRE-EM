// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'protection_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kiểm tra lại mỗi khi app quay về từ màn hình Cài đặt.

@ProviderFor(protectionChecklist)
final protectionChecklistProvider = ProtectionChecklistProvider._();

/// Kiểm tra lại mỗi khi app quay về từ màn hình Cài đặt.

final class ProtectionChecklistProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProtectionChecklist>,
          ProtectionChecklist,
          FutureOr<ProtectionChecklist>
        >
    with
        $FutureModifier<ProtectionChecklist>,
        $FutureProvider<ProtectionChecklist> {
  /// Kiểm tra lại mỗi khi app quay về từ màn hình Cài đặt.
  ProtectionChecklistProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'protectionChecklistProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$protectionChecklistHash();

  @$internal
  @override
  $FutureProviderElement<ProtectionChecklist> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProtectionChecklist> create(Ref ref) {
    return protectionChecklist(ref);
  }
}

String _$protectionChecklistHash() =>
    r'576bdc4ae3887f56a403e2c85652d650c869944d';
