import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../devices/domain/pairing_code.dart';
import '../data/extra_time_repository.dart';
import '../domain/extra_time_request.dart';

/// Mở bảng "Xin thêm thời gian" trên máy trẻ. Trả về true nếu đã gửi.
Future<bool> showExtraTimeSheet(
  BuildContext context, {
  required LinkedChild link,
  String? packageName,
  String? appName,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => ExtraTimeSheet(link: link, packageName: packageName, appName: appName),
  );
  return sent ?? false;
}

class ExtraTimeSheet extends ConsumerStatefulWidget {
  const ExtraTimeSheet({super.key, required this.link, this.packageName, this.appName});

  final LinkedChild link;

  /// Xin thêm cho riêng một app (khi app đó hết giờ); null = thêm vào giờ dùng máy chung.
  final String? packageName;
  final String? appName;

  @override
  ConsumerState<ExtraTimeSheet> createState() => _ExtraTimeSheetState();
}

class _ExtraTimeSheetState extends ConsumerState<ExtraTimeSheet> {
  int _minutes = extraTimeOptions.first;
  String? _preset;
  final _reason = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  String get _fullReason {
    final typed = _reason.text.trim();
    return [?_preset, if (typed.isNotEmpty) typed].join('. ');
  }

  Future<void> _send() async {
    if (_fullReason.isEmpty) {
      setState(() => _error = 'Con chọn hoặc viết lý do để bố mẹ hiểu nhé.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(extraTimeRepositoryProvider).create(
        widget.link,
        minutes: _minutes,
        reason: _fullReason,
        packageName: widget.packageName,
        appName: widget.packageName == null ? null : widget.appName,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _sending = false;
        _error = e is DataFailure ? e.message : mapDataError(e).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final forApp = widget.packageName != null && widget.appName != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              forApp ? 'Xin thêm giờ dùng ${widget.appName}' : 'Xin thêm thời gian',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary),
            ),
            const SizedBox(height: 4),
            Text('Bố mẹ sẽ nhận được yêu cầu và trả lời con.', style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            Text('Con cần thêm bao lâu?', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: [
                for (final m in extraTimeOptions)
                  ButtonSegment(value: m, label: Text(m == 60 ? '1 giờ' : '$m phút')),
              ],
              selected: {_minutes},
              showSelectedIcon: false,
              onSelectionChanged: _sending ? null : (value) => setState(() => _minutes = value.first),
            ),
            const SizedBox(height: 20),
            Text('Vì sao con cần thêm?', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final reason in extraTimeReasons)
                  ChoiceChip(
                    label: Text(reason),
                    selected: _preset == reason,
                    onSelected: _sending
                        ? null
                        : (selected) => setState(() {
                            _preset = selected ? reason : null;
                            _error = null;
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reason,
              enabled: !_sending,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Con muốn nói thêm (không bắt buộc)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            if (_error != null) ...[
              Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error)),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send_rounded),
              label: Text(_sending ? 'Đang gửi...' : 'Gửi bố mẹ'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Danh sách yêu cầu hôm nay trên máy trẻ (trạng thái có icon + chữ, không chỉ màu).
class TodayRequestsList extends StatelessWidget {
  const TodayRequestsList({super.key, required this.requests});

  final List<ExtraTimeRequest> requests;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (requests.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Yêu cầu hôm nay',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            for (final r in requests.take(5))
              ListTile(
                leading: Icon(
                  switch (r.status) {
                    RequestStatus.pending => Icons.hourglass_top_rounded,
                    RequestStatus.approved => Icons.check_circle_rounded,
                    RequestStatus.denied => Icons.cancel_rounded,
                  },
                  color: switch (r.status) {
                    RequestStatus.pending => scheme.onSurfaceVariant,
                    RequestStatus.approved => scheme.primary,
                    RequestStatus.denied => scheme.error,
                  },
                ),
                title: Text(
                  'Xin thêm ${r.minutes} phút${r.appName == null || r.packageName == null ? '' : ' cho ${r.appName}'}',
                ),
                subtitle: Text(r.status.label),
              ),
          ],
        ),
      ),
    );
  }
}
