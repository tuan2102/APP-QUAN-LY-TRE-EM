import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../protection/data/child_protection_service.dart';
import '../data/device_link_repository.dart';

part 'child_link_session.g.dart';

/// Chu kỳ máy con báo "còn online" (pin, giờ online) lên Firestore.
const childOnlineReportInterval = Duration(minutes: 5);

/// Phiên liên kết của máy con, chạy khi trang chính chế độ Trẻ em đang mở:
/// - Báo online ngay khi mở, mỗi 5 phút, và mỗi lần app quay lại từ nền.
/// - Theo dõi tài liệu thiết bị: bố mẹ bấm "Gỡ liên kết" (xóa tài liệu) thì máy con
///   tự xóa liên kết lưu trong máy và quay về màn hình hướng dẫn quét mã.
@riverpod
void childLinkSession(Ref ref) {
  final link = ref.watch(linkedChildProvider.select((value) => value.value));
  if (link == null) return;

  final repository = ref.watch(deviceLinkRepositoryProvider);

  unawaited(repository.reportOnline(link));
  final timer = Timer.periodic(childOnlineReportInterval, (_) {
    unawaited(repository.reportOnline(link));
  });
  final lifecycle = AppLifecycleListener(
    onResume: () => unawaited(repository.reportOnline(link)),
  );
  final subscription = repository.observeLinkActive(link).listen((active) {
    // Bố mẹ đã gỡ liên kết: quên liên kết, tắt chạy nền, xóa dữ liệu sử dụng trên máy
    if (!active) unawaited(ref.read(childProtectionServiceProvider).handleUnlinked());
  });

  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
    unawaited(subscription.cancel());
  });
}
