import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/router/app_routes.dart';
import '../../guard/data/guard_native_source.dart';
import '../../usage/data/usage_native_source.dart';
import '../../usage/presentation/usage_providers.dart';
import '../data/protection_native_source.dart';
import 'protection_providers.dart';

/// Màn hình hướng dẫn trẻ (hoặc bố mẹ cầm máy giúp) bật các quyền cần cho chế độ bảo vệ.
/// Mỗi khi quay lại từ Cài đặt, trạng thái tự được kiểm tra lại.
class ProtectionSetupScreen extends ConsumerWidget {
  const ProtectionSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final checklist = ref.watch(protectionChecklistProvider);
    final value = checklist.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Thiết lập bảo vệ')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  'Còn vài bước nhỏ nữa thôi!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bật các mục dưới đây để bố mẹ biết con dùng máy bao lâu và nhắc con nghỉ đúng giờ. '
                  'Con có thể nhờ bố mẹ làm giúp.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                if (value == null && checklist.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  _SetupStepCard(
                    number: 1,
                    icon: Icons.timelapse_rounded,
                    title: 'Xem thời gian dùng máy',
                    badge: 'Bắt buộc',
                    description:
                        'Bấm “Mở cài đặt” → chọn “Quản lý trẻ em” → bật “Cho phép theo dõi việc sử dụng” '
                        '→ bấm Quay lại.',
                    done: value?.usageAccess ?? false,
                    actionLabel: 'Mở cài đặt',
                    onAction: () => ref.read(usageNativeSourceProvider).openSettings(),
                  ),
                  const SizedBox(height: 12),
                  _SetupStepCard(
                    number: 2,
                    icon: Icons.notifications_active_rounded,
                    title: 'Thông báo',
                    badge: 'Nên bật',
                    description: 'Để hiện thông báo “Đang bảo vệ con bạn” và nhắc con khi sắp hết giờ.',
                    done: value?.notifications ?? false,
                    actionLabel: 'Cho phép',
                    onAction: () => _requestNotifications(ref),
                  ),
                  const SizedBox(height: 12),
                  _SetupStepCard(
                    number: 3,
                    icon: Icons.battery_charging_full_rounded,
                    title: 'Chạy nền ổn định',
                    badge: 'Nên bật',
                    description:
                        'Cho phép app chạy nền để máy không tự tắt chế độ bảo vệ khi tiết kiệm pin. '
                        'Chọn “Cho phép” trong hộp thoại hiện ra.',
                    done: value?.unrestrictedBattery ?? false,
                    actionLabel: 'Cho phép',
                    onAction: () => ref.read(protectionNativeSourceProvider).openBatteryOptimizationSettings(),
                  ),
                  const SizedBox(height: 12),
                  _SetupStepCard(
                    number: 4,
                    icon: Icons.lock_clock_rounded,
                    title: 'Khóa ứng dụng khi hết giờ',
                    badge: 'Nên bật',
                    description:
                        'Bấm “Mở cài đặt” → “Ứng dụng đã tải xuống” (hoặc “Dịch vụ đã cài đặt”) → '
                        '“Quản lý trẻ em – Khóa ứng dụng” → bật → “Cho phép”. '
                        'Dịch vụ chỉ biết app nào đang mở, không đọc nội dung màn hình.',
                    done: value?.accessibility ?? false,
                    actionLabel: 'Mở cài đặt',
                    onAction: () => ref.read(guardNativeSourceProvider).openAccessibilitySettings(),
                  ),
                  const SizedBox(height: 12),
                  _SetupStepCard(
                    number: 5,
                    icon: Icons.layers_rounded,
                    title: 'Hiện màn hình khóa',
                    badge: 'Nên bật',
                    description:
                        'Bật “Hiển thị trên các ứng dụng khác” để màn hình khóa hiện ngay khi hết giờ.',
                    done: value?.overlay ?? false,
                    actionLabel: 'Mở cài đặt',
                    onAction: () => ref.read(guardNativeSourceProvider).openOverlaySettings(),
                  ),
                  const SizedBox(height: 12),
                  _OemNotes(manufacturer: value?.manufacturer ?? ''),
                ],
                const SizedBox(height: 20),
                Card(
                  color: scheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lock_outline_rounded, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'App chỉ đọc tên ứng dụng và thời gian con dùng. App không đọc tin nhắn, '
                            'ảnh hay nội dung bên trong các ứng dụng.',
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: (value?.isReady ?? false) ? () => _finish(context, ref) : null,
                  icon: const Icon(Icons.check_rounded),
                  label: Text((value?.isReady ?? false) ? 'Xong' : 'Bật mục 1 để tiếp tục'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _close(context),
                  child: const Text('Để sau'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _requestNotifications(WidgetRef ref) async {
    final status = await Permission.notification.request();
    if (status.isPermanentlyDenied || status.isRestricted) {
      await ref.read(protectionNativeSourceProvider).openNotificationSettings();
    }
    ref.invalidate(protectionChecklistProvider);
  }

  void _finish(BuildContext context, WidgetRef ref) {
    // Trang chính nhận quyền mới -> phiên thu thập tự bật dịch vụ bảo vệ và tác vụ nền
    ref.invalidate(usagePermissionProvider);
    _close(context);
  }

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.childHome);
    }
  }
}

/// Ghi chú cho các hãng hay tự tắt app chạy nền / chặn Hỗ trợ tiếp cận.
class _OemNotes extends StatelessWidget {
  const _OemNotes({required this.manufacturer});

  final String manufacturer;

  @override
  Widget build(BuildContext context) {
    final brand = manufacturer.toLowerCase();
    final notes = <(String, String)>[
      (
        'Xiaomi / Redmi / POCO (MIUI, HyperOS)',
        'Cài đặt → Ứng dụng → Quản lý ứng dụng → Quản lý trẻ em → bật “Tự khởi động”; '
            'Tiết kiệm pin → “Không hạn chế”; Quyền khác → bật “Hiển thị cửa sổ bật lên khi chạy nền”. '
            'Khóa app trong màn Đa nhiệm (kéo xuống biểu tượng ổ khóa).',
      ),
      (
        'Oppo / Realme / OnePlus (ColorOS)',
        'Cài đặt → Pin → Quản lý mức tiêu thụ pin của ứng dụng → Quản lý trẻ em → cho phép '
            '“Hoạt động nền” và “Tự khởi chạy”. ColorOS có thể tự tắt Hỗ trợ tiếp cận sau khi '
            'dọn bộ nhớ: khóa app trong Đa nhiệm.',
      ),
      (
        'Samsung (One UI)',
        'Cài đặt → Pin → Giới hạn sử dụng nền → thêm Quản lý trẻ em vào “Ứng dụng không bao giờ ngủ”. '
            'Tắt “Tự động tối ưu hóa hằng ngày” trong Chăm sóc thiết bị.',
      ),
      (
        'Android 13 trở lên',
        'Nếu nút bật Hỗ trợ tiếp cận bị mờ (“Cài đặt bị hạn chế”): Cài đặt → Ứng dụng → '
            'Quản lý trẻ em → ⋮ (góc trên) → “Cho phép cài đặt bị hạn chế”, rồi bật lại.',
      ),
    ];
    // Hãng của máy này lên đầu
    notes.sort((a, b) {
      final aMatch = brand.isNotEmpty && a.$1.toLowerCase().contains(brand);
      final bMatch = brand.isNotEmpty && b.$1.toLowerCase().contains(brand);
      return aMatch == bMatch ? 0 : (aMatch ? -1 : 1);
    });

    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.phone_android_rounded),
        title: const Text('Lưu ý theo hãng điện thoại'),
        subtitle: Text(manufacturer.isEmpty ? 'Xiaomi, Oppo, Samsung...' : 'Máy này: $manufacturer'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note.$1, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(note.$2, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SetupStepCard extends StatelessWidget {
  const _SetupStepCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.badge,
    required this.description,
    required this.done,
    required this.actionLabel,
    required this.onAction,
  });

  final int number;
  final IconData icon;
  final String title;
  final String badge;
  final String description;
  final bool done;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: done ? scheme.secondaryContainer : scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: done ? scheme.primary : scheme.primaryContainer,
                  foregroundColor: done ? scheme.onPrimary : scheme.onPrimaryContainer,
                  child: done ? const Icon(Icons.check_rounded) : Icon(icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$number. $title',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        done ? 'Đã bật' : badge,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: done ? scheme.primary : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!done) ...[
              const SizedBox(height: 12),
              Text(description, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
                  onPressed: onAction,
                  child: Text(actionLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
