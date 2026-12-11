import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../shared/formatters/date_text.dart';
import '../../../shared/widgets/error_card.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/data/child_repository.dart';
import '../../children/domain/child_profile.dart';
import '../data/extra_time_repository.dart';
import '../domain/extra_time_request.dart';

/// Bước 7: phụ huynh duyệt yêu cầu "Xin thêm thời gian" (Đồng ý / Từ chối).
class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  final _busyIds = <String>{};

  Future<void> _respond(ExtraTimeRequest request, bool approve) async {
    if (_busyIds.contains(request.id)) return;
    setState(() => _busyIds.add(request.id));
    final user = ref.read(currentParentUserProvider);
    try {
      await ref.read(extraTimeRepositoryProvider).respond(
        widget.childId,
        request.id,
        approve: approve,
        responderName: user?.displayName ?? user?.email,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve ? 'Đã đồng ý thêm ${request.minutes} phút. Máy con nhận ngay khi có mạng.' : 'Đã từ chối yêu cầu.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mapDataError(e).message)));
    } finally {
      if (mounted) setState(() => _busyIds.remove(request.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final requestsAsync = ref.watch(recentRequestsProvider(widget.childId));
    final child = ref.watch(childDetailProvider(widget.childId)).value;
    final canEdit = child?.canEditRules(ref.watch(currentParentUserProvider)?.uid) ?? false;
    final today = formatIsoDate(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Xin thêm thời gian')),
      body: requestsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorCard(
              message: mapDataError(error).message,
              onRetry: () => ref.invalidate(recentRequestsProvider(widget.childId)),
            ),
          ),
        ),
        data: (requests) {
          if (requests.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.more_time_rounded, size: 56, color: scheme.primary),
                    const SizedBox(height: 12),
                    Text('Chưa có yêu cầu nào', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Khi hết giờ, con có thể bấm “Xin thêm thời gian” trên máy. Yêu cầu sẽ hiện ở đây.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          }
          final active = requests.where((r) => r.isPending && r.date == today).toList();
          final history = requests.where((r) => !(r.isPending && r.date == today)).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (active.isNotEmpty) ...[
                Text('Đang chờ bạn trả lời', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final r in active)
                  _RequestCard(
                    request: r,
                    highlight: true,
                    actions: canEdit
                        ? Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _busyIds.contains(r.id) ? null : () => _respond(r, false),
                                  child: const Text('Từ chối'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: _busyIds.contains(r.id) ? null : () => _respond(r, true),
                                  child: Text('Đồng ý +${r.minutes} phút'),
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Bạn có quyền “Chỉ xem” nên không trả lời được yêu cầu này.',
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                  ),
                const SizedBox(height: 16),
              ],
              if (history.isNotEmpty) ...[
                Text('Gần đây', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final r in history) _RequestCard(request: r, expired: r.isPending),
              ],
              const SizedBox(height: 8),
              Text(
                'Thời gian được thêm chỉ có tác dụng trong ngày con xin.',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, this.actions, this.highlight = false, this.expired = false});

  final ExtraTimeRequest request;
  final Widget? actions;
  final bool highlight;
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final r = request;
    final (IconData icon, Color color, String label) = expired
        ? (Icons.schedule_rounded, scheme.onSurfaceVariant, 'Hết hạn (không trả lời trong ngày)')
        : switch (r.status) {
            RequestStatus.pending => (Icons.hourglass_top_rounded, scheme.tertiary, 'Đang chờ'),
            RequestStatus.approved => (Icons.check_circle_rounded, scheme.primary, 'Đã đồng ý'),
            RequestStatus.denied => (Icons.cancel_rounded, scheme.error, 'Đã từ chối'),
          };
    final created = r.createdAt;
    final when = created == null
        ? r.date
        : '${clockText(created.hour, created.minute)} · ${weekdayName(created)} ${dayMonthText(created)}';

    return Card(
      color: highlight ? scheme.primaryContainer.withValues(alpha: 0.5) : null,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Xin thêm ${r.minutes} phút${r.appName == null ? '' : ' cho ${r.appName}'}',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 4),
                Text(label, style: theme.textTheme.labelMedium),
              ],
            ),
            if (r.reason.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Lý do: ${r.reason}'),
            ],
            const SizedBox(height: 4),
            Text(
              [when, if (r.respondedByName != null && !r.isPending) 'Trả lời: ${r.respondedByName}'].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (actions != null) ...[const SizedBox(height: 12), actions!],
          ],
        ),
      ),
    );
  }
}
