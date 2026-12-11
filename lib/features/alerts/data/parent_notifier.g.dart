// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(parentNotifications)
final parentNotificationsProvider = ParentNotificationsProvider._();

final class ParentNotificationsProvider
    extends $FunctionalProvider<ParentNotifier, ParentNotifier, ParentNotifier>
    with $Provider<ParentNotifier> {
  ParentNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'parentNotificationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$parentNotificationsHash();

  @$internal
  @override
  $ProviderElement<ParentNotifier> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ParentNotifier create(Ref ref) {
    return parentNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ParentNotifier value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ParentNotifier>(value),
    );
  }
}

String _$parentNotificationsHash() =>
    r'2b713dfe5f284bbadbe17d03abe7a8870a16a0b8';

/// Chạy suốt khi phụ huynh đăng nhập (app.dart watch): nghe yêu cầu + cảnh báo của mọi hồ sơ trẻ.

@ProviderFor(parentAlertsWatcher)
final parentAlertsWatcherProvider = ParentAlertsWatcherProvider._();

/// Chạy suốt khi phụ huynh đăng nhập (app.dart watch): nghe yêu cầu + cảnh báo của mọi hồ sơ trẻ.

final class ParentAlertsWatcherProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Chạy suốt khi phụ huynh đăng nhập (app.dart watch): nghe yêu cầu + cảnh báo của mọi hồ sơ trẻ.
  ParentAlertsWatcherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'parentAlertsWatcherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$parentAlertsWatcherHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return parentAlertsWatcher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$parentAlertsWatcherHash() =>
    r'9497cd9e2e9830cbb1bb5893be707e396bf6b36d';
