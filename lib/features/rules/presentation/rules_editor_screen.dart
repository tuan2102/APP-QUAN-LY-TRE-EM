import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../shared/formatters/date_text.dart';
import '../../../shared/formatters/duration_text.dart';
import '../../../shared/widgets/error_card.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/data/child_repository.dart';
import '../data/rules_repository.dart';
import '../domain/child_rules.dart';

/// Bước 7 + 11: giới hạn mỗi ngày, khung giờ ngủ/học, nghỉ giải lao, nhắc nhở.
///
/// Phụ huynh "Chỉ xem" thấy toàn bộ nhưng không sửa được.
class RulesEditorScreen extends ConsumerWidget {
  const RulesEditorScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(childRulesProvider(childId));
    final child = ref.watch(childDetailProvider(childId)).value;
    final me = ref.watch(currentParentUserProvider)?.uid;

    return rulesAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Giới hạn & lịch')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Giới hạn & lịch')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorCard(
              message: mapDataError(error).message,
              onRetry: () => ref.invalidate(childRulesProvider(childId)),
            ),
          ),
        ),
      ),
      data: (rules) => _RulesForm(
        key: ValueKey(childId),
        childId: childId,
        childName: child?.name ?? 'con',
        initial: rules,
        canEdit: child?.canEditRules(me) ?? false,
        updatedByName: rules.updatedBy == null ? null : child?.parentNames[rules.updatedBy],
      ),
    );
  }
}

class _RulesForm extends ConsumerStatefulWidget {
  const _RulesForm({
    super.key,
    required this.childId,
    required this.childName,
    required this.initial,
    required this.canEdit,
    required this.updatedByName,
  });

  final String childId;
  final String childName;
  final ChildRules initial;
  final bool canEdit;
  final String? updatedByName;

  @override
  ConsumerState<_RulesForm> createState() => _RulesFormState();
}

class _RulesFormState extends ConsumerState<_RulesForm> {
  late ChildRules _saved = _strip(widget.initial);
  late ChildRules _draft = _saved;
  bool _saving = false;

  static ChildRules _strip(ChildRules r) => r.copyWith(updatedAt: null, updatedBy: null);

  bool get _dirty => _draft != _saved;

  @override
  void didUpdateWidget(covariant _RulesForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Phụ huynh khác vừa lưu: nếu mình chưa sửa gì thì cập nhật theo
    final incoming = _strip(widget.initial);
    if (incoming != _saved && !_dirty) {
      _saved = incoming;
      _draft = incoming;
    }
  }

  void _update(ChildRules Function(ChildRules) change) {
    if (!widget.canEdit) return;
    setState(() => _draft = change(_draft));
  }

  Future<void> _save() async {
    if (_saving || !_dirty) return;
    setState(() => _saving = true);
    try {
      await ref.read(rulesRepositoryProvider).saveRules(widget.childId, _draft);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = _draft;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu. Máy của con áp dụng ngay khi có mạng.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mapDataError(e).message)));
    }
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Bỏ thay đổi?'),
        content: const Text('Bạn chưa lưu các thay đổi về giới hạn và lịch.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Ở lại')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Bỏ thay đổi')),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _editSchedule([int? index]) async {
    final existing = index == null ? null : _draft.schedules[index];
    final result = await showModalBottomSheet<_ScheduleEditResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ScheduleEditor(initial: existing),
    );
    if (result == null) return;
    _update((r) {
      final list = [...r.schedules];
      if (result.delete) {
        if (index != null) list.removeAt(index);
      } else if (index == null) {
        list.add(result.window!);
      } else {
        list[index] = result.window!;
      }
      return r.copyWith(schedules: list);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final r = _draft;
    final enabled = widget.canEdit && !_saving;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmDiscard() && mounted) {
          setState(() => _draft = _saved);
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Giới hạn & lịch')),
        bottomNavigationBar: widget.canEdit
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton.icon(
                    onPressed: _dirty && !_saving ? _save : null,
                    icon: _saving
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save_rounded),
                    label: Text(_dirty ? 'Lưu thay đổi' : 'Đã lưu'),
                  ),
                ),
              )
            : null,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (!widget.canEdit)
              Card(
                color: scheme.secondaryContainer,
                child: ListTile(
                  leading: Icon(Icons.visibility_outlined, color: scheme.onSecondaryContainer),
                  title: Text(
                    'Bạn có quyền “Chỉ xem” - chỉ phụ huynh chính hoặc người được sửa luật mới thay đổi được.',
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                ),
              ),
            const _SectionTitle('Giới hạn mỗi ngày', icon: Icons.hourglass_bottom_rounded),
            _LimitCard(
              title: 'Ngày thường (T2 - T6)',
              minutes: r.weekdayLimitMinutes,
              enabled: enabled,
              onChanged: (m) => _update((r) => r.copyWith(weekdayLimitMinutes: m)),
            ),
            _LimitCard(
              title: 'Cuối tuần (T7, CN)',
              minutes: r.weekendLimitMinutes,
              enabled: enabled,
              onChanged: (m) => _update((r) => r.copyWith(weekendLimitMinutes: m)),
            ),
            _Hint(
              'Hết giờ, ${widget.childName} chỉ dùng được các app “luôn được phép” (gọi điện, học tập…). '
              'Máy con nhắc trước 10 và 5 phút. Giới hạn từng app đặt ở mục “Ứng dụng”.',
            ),
            const _SectionTitle('Khung giờ ngủ & học', icon: Icons.bedtime_rounded),
            if (r.schedules.isEmpty)
              const _Hint('Chưa có khung giờ nào. Trong khung giờ, con chỉ dùng được app “luôn được phép”.'),
            for (var i = 0; i < r.schedules.length; i++)
              Card(
                child: ListTile(
                  leading: Icon(
                    r.schedules[i].type == ScheduleType.sleep ? Icons.bedtime_rounded : Icons.menu_book_rounded,
                    color: scheme.primary,
                  ),
                  title: Text(
                    '${r.schedules[i].type.label}: ${minuteOfDayText(r.schedules[i].startMinute)} - '
                    '${minuteOfDayText(r.schedules[i].endMinute)}'
                    '${r.schedules[i].crossesMidnight ? ' (hôm sau)' : ''}',
                  ),
                  subtitle: Text(weekdaysText(r.schedules[i].days)),
                  trailing: enabled ? const Icon(Icons.edit_rounded) : null,
                  onTap: enabled ? () => _editSchedule(i) : null,
                ),
              ),
            if (enabled)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _editSchedule(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Thêm khung giờ'),
                ),
              ),
            const _SectionTitle('Nghỉ giải lao', icon: Icons.self_improvement_rounded),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Bắt nghỉ khi dùng liên tục'),
                    subtitle: const Text('Nhắc trước 2 phút, đến giờ thì khóa máy trong lúc nghỉ'),
                    value: r.breakRule.enabled,
                    onChanged: enabled ? (v) => _update((r) => r.copyWith.breakRule(enabled: v)) : null,
                  ),
                  if (r.breakRule.enabled) ...[
                    _SliderRow(
                      label: 'Sau ${r.breakRule.afterMinutes} phút dùng liên tục',
                      value: r.breakRule.afterMinutes,
                      min: 15,
                      max: 120,
                      step: 5,
                      enabled: enabled,
                      onChanged: (v) => _update((r) => r.copyWith.breakRule(afterMinutes: v)),
                    ),
                    _SliderRow(
                      label: 'Nghỉ ${r.breakRule.breakMinutes} phút',
                      value: r.breakRule.breakMinutes,
                      min: 5,
                      max: 30,
                      step: 5,
                      enabled: enabled,
                      onChanged: (v) => _update((r) => r.copyWith.breakRule(breakMinutes: v)),
                    ),
                  ],
                ],
              ),
            ),
            const _SectionTitle('Nhắc nhở & bảo vệ', icon: Icons.notifications_active_rounded),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Nhắc nghỉ mắt 20-20-20'),
                    subtitle: const Text('Mỗi 20 phút, nhìn xa 6 m trong 20 giây'),
                    value: r.eyeRestReminder,
                    onChanged: enabled ? (v) => _update((r) => r.copyWith(eyeRestReminder: v)) : null,
                  ),
                  SwitchListTile(
                    title: const Text('Nhắc trước giờ ngủ 15 phút'),
                    value: r.bedtimeReminder,
                    onChanged: enabled ? (v) => _update((r) => r.copyWith(bedtimeReminder: v)) : null,
                  ),
                  SwitchListTile(
                    title: const Text('Khóa app mới cài cho đến khi duyệt'),
                    subtitle: const Text('Bố mẹ nhận cảnh báo khi con cài app mới'),
                    value: r.lockNewApps,
                    onChanged: enabled ? (v) => _update((r) => r.copyWith(lockNewApps: v)) : null,
                  ),
                  SwitchListTile(
                    title: const Text('Bảo vệ mắt bằng camera trước'),
                    subtitle: const Text(
                      'Nhắc con ngồi xa khi quá gần (< 25 cm) và nhắc đi ngủ khi buồn ngủ sau 21h. '
                      'Xử lý ngay trên máy, không lưu và không gửi ảnh; chỉ gửi số lần nhắc. '
                      'Con được thông báo rõ và thấy biểu tượng khi camera bật.',
                    ),
                    isThreeLine: true,
                    value: r.faceDistanceCheck,
                    onChanged: enabled ? (v) => _update((r) => r.copyWith(faceDistanceCheck: v)) : null,
                  ),
                ],
              ),
            ),
            if (widget.initial.updatedAt != null) ...[
              const SizedBox(height: 12),
              Text(
                'Cập nhật lần cuối: ${clockText(widget.initial.updatedAt!.hour, widget.initial.updatedAt!.minute)} '
                '${fullDateText(widget.initial.updatedAt!)}'
                '${widget.updatedByName == null ? '' : ' bởi ${widget.updatedByName}'}',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(text, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    );
  }
}

/// Bật/tắt giới hạn + thanh kéo 15 phút - 8 giờ (bước 15 phút).
class _LimitCard extends StatelessWidget {
  const _LimitCard({required this.title, required this.minutes, required this.enabled, required this.onChanged});

  static const _min = 15;
  static const _max = 480;
  static const _default = 120;

  final String title;
  final int? minutes;
  final bool enabled;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = minutes;
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: Text(title),
            subtitle: Text(value == null ? 'Không giới hạn' : 'Tối đa ${durationText(Duration(minutes: value))} mỗi ngày'),
            value: value != null,
            onChanged: enabled ? (on) => onChanged(on ? _default : null) : null,
          ),
          if (value != null)
            _SliderRow(
              label: durationText(Duration(minutes: value)),
              value: value.clamp(_min, _max),
              min: _min,
              max: _max,
              step: 15,
              enabled: enabled,
              onChanged: onChanged,
            ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
      child: Row(
        children: [
          SizedBox(width: 150, child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Expanded(
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: (max - min) ~/ step,
              label: label,
              onChanged: enabled ? (v) => onChanged(v.round()) : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleEditResult {
  const _ScheduleEditResult.save(ScheduleWindow this.window) : delete = false;
  const _ScheduleEditResult.delete() : window = null, delete = true;

  final ScheduleWindow? window;
  final bool delete;
}

class _ScheduleEditor extends StatefulWidget {
  const _ScheduleEditor({this.initial});

  final ScheduleWindow? initial;

  @override
  State<_ScheduleEditor> createState() => _ScheduleEditorState();
}

class _ScheduleEditorState extends State<_ScheduleEditor> {
  late ScheduleType _type = widget.initial?.type ?? ScheduleType.sleep;
  late Set<int> _days = {...?widget.initial?.days};
  late int _start = widget.initial?.startMinute ?? 21 * 60;
  late int _end = widget.initial?.endMinute ?? (6 * 60 + 30);
  String? _error;

  void _applyPreset(ScheduleType type) {
    setState(() {
      _type = type;
      if (widget.initial != null) return;
      if (type == ScheduleType.sleep) {
        _start = 21 * 60;
        _end = 6 * 60 + 30;
        _days = {1, 2, 3, 4, 5, 6, 7};
      } else {
        _start = 19 * 60;
        _end = 20 * 60 + 30;
        _days = {1, 2, 3, 4, 5};
      }
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.initial == null) _days = {1, 2, 3, 4, 5, 6, 7};
  }

  Future<void> _pickTime(bool isStart) async {
    final current = isStart ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      helpText: isStart ? 'Bắt đầu' : 'Kết thúc',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      final minute = picked.hour * 60 + picked.minute;
      if (isStart) {
        _start = minute;
      } else {
        _end = minute;
      }
      _error = null;
    });
  }

  void _submit() {
    if (_days.isEmpty) {
      setState(() => _error = 'Chọn ít nhất 1 ngày');
      return;
    }
    if (_start == _end) {
      setState(() => _error = 'Giờ bắt đầu và kết thúc phải khác nhau');
      return;
    }
    Navigator.of(context).pop(
      _ScheduleEditResult.save(
        ScheduleWindow(type: _type, days: _days.toList()..sort(), startMinute: _start, endMinute: _end),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final crosses = _end <= _start;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initial == null ? 'Thêm khung giờ' : 'Sửa khung giờ',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ScheduleType>(
              segments: const [
                ButtonSegment(value: ScheduleType.sleep, icon: Icon(Icons.bedtime_rounded), label: Text('Giờ ngủ')),
                ButtonSegment(value: ScheduleType.study, icon: Icon(Icons.menu_book_rounded), label: Text('Giờ học')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => _applyPreset(s.first),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(true),
                    child: Text('Từ ${minuteOfDayText(_start)}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(false),
                    child: Text('Đến ${minuteOfDayText(_end)}${crosses ? ' (hôm sau)' : ''}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Áp dụng các ngày', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(weekdayShortOf(d)),
                    selected: _days.contains(d),
                    onSelected: (on) => setState(() {
                      on ? _days.add(d) : _days.remove(d);
                      _error = null;
                    }),
                  ),
              ],
            ),
            if (crosses) ...[
              const SizedBox(height: 8),
              Text(
                'Khung giờ kéo qua nửa đêm: các ngày đã chọn là ngày bắt đầu.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                if (widget.initial != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                    onPressed: () => Navigator.of(context).pop(const _ScheduleEditResult.delete()),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Xóa'),
                  ),
                const Spacer(),
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
                const SizedBox(width: 8),
                FilledButton(onPressed: _submit, child: const Text('Xong')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
