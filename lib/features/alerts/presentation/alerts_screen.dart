import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/formatters/date_text.dart';
import '../../../shared/widgets/error_card.dart';
import '../data/alerts_repository.dart';
import '../domain/child_alert.dart';

/// Cảnh báo từ máy con: cố mở app bị chặn (Bước 9), app mới cài (Bước 10).
///
/// Mở màn hình là đánh dấu đã đọc; các cảnh báo mới vẫn được tô nổi trong lần xem này.
class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  /// Cảnh báo chưa đọc lúc mở màn hình (để vẫn tô nổi sau khi đã đánh dấu đọc).
  final _freshIds = <String>{};

  void _markRead(List<ChildAlert> alerts) {
    final unread = alerts.where((a) => !a.isRead).map((a) => a.id).toList();
    if (unread.isEmpty) return;
    _freshIds.addAll(unread);
    ref.read(alertsRepositoryProvider).markRead(widget.childId, unread).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final alertsAsync = ref.watch(childAlertsProvider(widget.childId));

    ref.listen(childAlertsProvider(widget.childId), (_, next) {
      final alerts = next.value;
      if (alerts != null) _markRead(alerts);
    });
    // Lần đầu dữ liệu đã có sẵn (từ cache) thì listen không chạy -> đánh dấu sau khung hình đầu
    final initial = alertsAsync.value;
    if (initial != null && initial.any((a) => !a.isRead && !_freshIds.contains(a.id))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _markRead(initial);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cảnh báo')),
      body: alertsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorCard(
              message: mapDataError(error).message,
              onRetry: () => ref.invalidate(childAlertsProvider(widget.childId)),
            ),
          ),
        ),
        data: (alerts) {
          if (alerts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 56, color: scheme.primary),
                    const SizedBox(height: 12),
                    Text('Chưa có cảnh báo nào', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Bạn sẽ thấy ở đây khi con cố mở app bị chặn hoặc cài app mới.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: alerts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final alert = alerts[index];
              final fresh = !alert.isRead || _freshIds.contains(alert.id);
              final (IconData icon, Color color) = switch (alert.type) {
                AlertType.blockedApp => (Icons.block_rounded, scheme.error),
                AlertType.newApp => (Icons.new_releases_rounded, scheme.tertiary),
                AlertType.other => (Icons.info_outline_rounded, scheme.primary),
              };
              final created = alert.createdAt;
              return Card(
                color: fresh ? scheme.secondaryContainer.withValues(alpha: 0.6) : null,
                child: ListTile(
                  leading: Icon(icon, color: color),
                  title: Text(
                    alert.title,
                    style: TextStyle(fontWeight: fresh ? FontWeight.w700 : FontWeight.w500),
                  ),
                  subtitle: Text(
                    [
                      if (alert.message.isNotEmpty) alert.message,
                      if (created != null)
                        '${clockText(created.hour, created.minute)} · ${weekdayName(created)} ${dayMonthText(created)}',
                    ].join('\n'),
                  ),
                  isThreeLine: alert.message.isNotEmpty && created != null,
                  trailing: alert.type == AlertType.newApp || alert.type == AlertType.blockedApp
                      ? const Icon(Icons.chevron_right_rounded)
                      : null,
                  onTap: alert.type == AlertType.other
                      ? null
                      : () => context.push(AppRoutes.childAppsPath(widget.childId)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
