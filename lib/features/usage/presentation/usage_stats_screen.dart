import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/formatters/date_text.dart';
import '../../../shared/formatters/duration_text.dart';
import '../../../shared/widgets/error_card.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../apps/data/managed_apps_repository.dart';
import '../../children/data/child_repository.dart';
import '../../children/domain/child_profile.dart';
import '../data/usage_stats_repository.dart';
import '../../rules/data/rules_repository.dart';
import '../domain/usage_stats.dart';
import 'widgets/category_share_bar.dart';
import 'widgets/daily_usage_chart.dart';
import 'widgets/hourly_opens_chart.dart';
import 'widgets/top_apps_list.dart';

/// Thống kê thời gian dùng máy của một trẻ theo Ngày / Tuần / Tháng (Bước 6).
/// Số liệu đọc realtime từ Firestore: máy trẻ gửi lên là màn hình tự cập nhật.
class UsageStatsScreen extends ConsumerStatefulWidget {
  const UsageStatsScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<UsageStatsScreen> createState() => _UsageStatsScreenState();
}

class _UsageStatsScreenState extends ConsumerState<UsageStatsScreen> {
  late StatsWindow _window = StatsWindow(StatsPeriod.day, DateTime.now());

  void _setPeriod(StatsPeriod period) => setState(() {
    // Đổi kiểu xem nhưng giữ ngày đang xem (ví dụ đang xem 03/12 -> tuần/tháng chứa 03/12)
    _window = StatsWindow(period, _window.anchor);
  });

  void _shift(int direction) => setState(() => _window = _window.shift(direction));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final child = ref.watch(childDetailProvider(widget.childId)).value;
    final children = ref.watch(childrenListProvider).value ?? const <ChildProfile>[];
    final summaryAsync = ref.watch(usageSummaryProvider(widget.childId, _window));
    final icons = <String, Uint8List>{
      for (final app in ref.watch(managedAppsProvider(widget.childId)).value ?? const [])
        if (app.icon != null) app.packageName: app.icon!,
    };
    final eyeCheckOn = ref.watch(childRulesProvider(widget.childId)).value?.faceDistanceCheck ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê sử dụng'),
        actions: [
          if (children.length > 1)
            _ChildSwitcher(current: widget.childId, children: children)
          else if (child != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ProfileAvatar(name: child.name, photoUrl: child.photoUrl, size: 36),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (child != null)
                Text(
                  'Thời gian ${child.name} dùng máy',
                  style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              const SizedBox(height: 12),
              SegmentedButton<StatsPeriod>(
                segments: [
                  for (final p in StatsPeriod.values) ButtonSegment(value: p, label: Text(p.label)),
                ],
                selected: {_window.period},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => _setPeriod(selection.first),
              ),
              const SizedBox(height: 8),
              _PeriodNavigator(window: _window, onShift: _shift),
              const SizedBox(height: 8),
              switch (summaryAsync) {
                AsyncValue(:final value?) => _SummaryContent(summary: value, icons: icons, showEyeCare: eyeCheckOn),
                AsyncValue(:final error?) => ErrorCard(
                  message: error is DataFailure ? error.message : 'Không tải được thống kê.',
                  onRetry: () => ref.invalidate(usageSummaryProvider(widget.childId, _window)),
                ),
                _ => const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildSwitcher extends StatelessWidget {
  const _ChildSwitcher({required this.current, required this.children});

  final String current;
  final List<ChildProfile> children;

  @override
  Widget build(BuildContext context) {
    final selected = children.where((c) => c.id == current).firstOrNull;
    return PopupMenuButton<String>(
      tooltip: 'Chọn trẻ',
      initialValue: current,
      onSelected: (id) {
        if (id != current) context.replace(AppRoutes.childStatsPath(id));
      },
      itemBuilder: (context) => [
        for (final c in children)
          PopupMenuItem(
            value: c.id,
            child: Row(
              children: [
                ProfileAvatar(name: c.name, photoUrl: c.photoUrl, size: 32),
                const SizedBox(width: 12),
                Text(c.name),
              ],
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected != null) ProfileAvatar(name: selected.name, photoUrl: selected.photoUrl, size: 32),
            const Icon(Icons.arrow_drop_down_rounded),
          ],
        ),
      ),
    );
  }
}

class _PeriodNavigator extends StatelessWidget {
  const _PeriodNavigator({required this.window, required this.onShift});

  final StatsWindow window;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: 'Kỳ trước',
          onPressed: () => onShift(-1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            periodTitle(window),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: 'Kỳ sau',
          onPressed: window.hasNext ? () => onShift(1) : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

/// "Hôm nay, 11/12" · "Tuần này (07/12 – 13/12)" · "Tháng 12/2026"
String periodTitle(StatsWindow window) {
  final range = window.current;
  final last = DateTime(range.end.year, range.end.month, range.end.day - 1);
  switch (window.period) {
    case StatsPeriod.day:
      final diff = window.today.difference(window.anchor).inDays;
      final prefix = switch (diff) {
        0 => 'Hôm nay, ',
        1 => 'Hôm qua, ',
        _ => '',
      };
      return '$prefix${fullDateText(window.anchor)}';
    case StatsPeriod.week:
      final prefix = window.isOngoing ? 'Tuần này ' : 'Tuần ';
      return '$prefix(${dayMonthText(range.start)} – ${dayMonthText(last)})';
    case StatsPeriod.month:
      return 'Tháng ${range.start.month}/${range.start.year}';
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({required this.summary, required this.icons, required this.showEyeCare});

  final UsageSummary summary;
  final Map<String, Uint8List> icons;
  final bool showEyeCare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final period = summary.window.period;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TotalCard(summary: summary),
        const SizedBox(height: 16),
        _Section(
          title: period == StatsPeriod.day ? 'Thời gian dùng 7 ngày gần đây' : 'Thời gian dùng mỗi ngày',
          subtitle: 'Chạm vào cột để xem số liệu từng ngày',
          child: DailyUsageChart(summary: summary),
        ),
        const SizedBox(height: 16),
        if (summary.isEmpty)
          _EmptyHint(isOngoing: summary.window.isOngoing)
        else ...[
          _Section(
            title: 'Theo nhóm ứng dụng',
            child: CategoryShareBar(categories: summary.categories),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Top 5 ứng dụng dùng nhiều nhất',
            child: TopAppsList(apps: summary.apps, icons: icons),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Mở ứng dụng theo giờ',
            subtitle: 'Số lần con mở app trong từng giờ. Chạm vào cột để xem app nào',
            child: HourlyOpensChart(opensByHour: summary.opensByHour),
          ),
        ],
        if (showEyeCare || summary.eyeTooClose > 0 || summary.eyeSleepy > 0) ...[
          const SizedBox(height: 16),
          _Section(title: 'Bảo vệ mắt', child: EyeCareSummary(summary: summary)),
        ],
        const SizedBox(height: 16),
        _DailyTable(summary: summary),
        const SizedBox(height: 12),
        Text(
          'Máy của con gửi số liệu lên khoảng 15 phút/lần, nên có thể chậm hơn thực tế một chút.',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.summary});

  final UsageSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final window = summary.window;
    final change = summary.changePercent;
    final compareLabel = switch (window.period) {
      StatsPeriod.day => 'so với hôm trước',
      StatsPeriod.week => window.isOngoing ? 'so với cùng kỳ tuần trước' : 'so với tuần trước',
      StatsPeriod.month => window.isOngoing ? 'so với cùng kỳ tháng trước' : 'so với tháng trước',
    };

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tổng thời gian', style: theme.textTheme.titleSmall?.copyWith(color: scheme.onPrimaryContainer)),
            const SizedBox(height: 4),
            Text(
              durationText(Duration(minutes: summary.totalMinutes), zeroAsMinutes: true),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            if (change == null)
              Text(
                'Chưa có dữ liệu kỳ trước để so sánh',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
              )
            else
              _ChangeChip(percent: change, label: compareLabel),
            if (window.period != StatsPeriod.day) ...[
              const SizedBox(height: 12),
              Text(
                'Trung bình ${durationText(Duration(minutes: summary.averagePerDay), zeroAsMinutes: true)} mỗi ngày'
                ' · ${summary.activeDays} ngày có dùng máy',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Mức thay đổi: tăng thời gian dùng máy là điều cần chú ý -> mũi tên + chữ, không chỉ dựa vào màu.
class _ChangeChip extends StatelessWidget {
  const _ChangeChip({required this.percent, required this.label});

  final double percent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rounded = percent.round();
    final (icon, text, background, foreground) = switch (rounded) {
      > 0 => (Icons.trending_up_rounded, 'Tăng $rounded%', scheme.errorContainer, scheme.onErrorContainer),
      < 0 => (Icons.trending_down_rounded, 'Giảm ${-rounded}%', scheme.tertiaryContainer, scheme.onTertiaryContainer),
      _ => (Icons.trending_flat_rounded, 'Không đổi', scheme.surface, scheme.onSurface),
    };

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 4),
              Text(text, style: theme.textTheme.labelLarge?.copyWith(color: foreground, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            if (subtitle != null)
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.isOngoing});

  final bool isOngoing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.hourglass_empty_rounded, size: 36, color: scheme.onSurfaceVariant),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                isOngoing
                    ? 'Chưa có số liệu. Hãy liên kết máy của con và bật quyền “Xem thời gian dùng máy” trên máy con.'
                    : 'Không có số liệu trong khoảng thời gian này.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bảng số liệu từng ngày (cho người không đọc được biểu đồ / cần con số chính xác).
class _DailyTable extends StatelessWidget {
  const _DailyTable({required this.summary});

  final UsageSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = summary.dailyMinutes.reversed.where((p) => !p.day.isAfter(summary.window.today)).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.table_rows_rounded),
        title: const Text('Xem số liệu từng ngày'),
        children: [
          for (final p in rows)
            ListTile(
              dense: true,
              title: Text('${weekdayName(p.day)}, ${dayMonthText(p.day)}'),
              trailing: Text(
                durationText(Duration(minutes: p.minutes), zeroAsMinutes: true),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
