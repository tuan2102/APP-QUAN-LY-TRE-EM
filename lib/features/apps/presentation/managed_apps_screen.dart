import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../shared/formatters/duration_text.dart';
import '../../../shared/widgets/error_card.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/data/child_repository.dart';
import '../../usage/domain/app_usage.dart';
import '../../usage/presentation/app_category_icon.dart';
import '../data/managed_apps_repository.dart';
import '../domain/managed_app.dart';

enum _AppFilter {
  all('Tất cả'),
  pending('Chờ duyệt'),
  blocked('Đã chặn'),
  always('Luôn được phép'),
  limited('Có giới hạn');

  const _AppFilter(this.label);

  final String label;

  bool matches(ManagedApp a) => switch (this) {
    _AppFilter.all => true,
    _AppFilter.pending => a.status == AppStatus.pending,
    _AppFilter.blocked => a.status == AppStatus.blocked,
    _AppFilter.always => a.alwaysAllowed,
    _AppFilter.limited => a.dailyLimitMinutes != null,
  };
}

/// Bước 10: app trên máy con - bật/tắt, luôn được phép, giới hạn riêng, sửa nhóm, duyệt app mới.
class ManagedAppsScreen extends ConsumerStatefulWidget {
  const ManagedAppsScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<ManagedAppsScreen> createState() => _ManagedAppsScreenState();
}

class _ManagedAppsScreenState extends ConsumerState<ManagedAppsScreen> {
  _AppFilter _filter = _AppFilter.all;
  String _query = '';

  Future<void> _update(
    ManagedApp app, {
    AppStatus? status,
    bool? alwaysAllowed,
    int? limit,
    bool clearLimit = false,
    AppCategory? category,
  }) async {
    try {
      await ref.read(managedAppsRepositoryProvider).updateApp(
        widget.childId,
        app.packageName,
        status: status,
        alwaysAllowed: alwaysAllowed,
        dailyLimitMinutes: limit,
        clearLimit: clearLimit,
        category: category,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mapDataError(e).message)));
    }
  }

  void _openDetail(ManagedApp app, bool canEdit) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AppDetailSheet(
        childId: widget.childId,
        packageName: app.packageName,
        canEdit: canEdit,
        onUpdate: _update,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final appsAsync = ref.watch(managedAppsProvider(widget.childId));
    final child = ref.watch(childDetailProvider(widget.childId)).value;
    final canEdit = child?.canEditRules(ref.watch(currentParentUserProvider)?.uid) ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Ứng dụng của con')),
      body: appsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorCard(
              message: mapDataError(error).message,
              onRetry: () => ref.invalidate(managedAppsProvider(widget.childId)),
            ),
          ),
        ),
        data: (all) {
          final installed = all.where((a) => !a.uninstalled).toList();
          if (installed.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.apps_rounded, size: 56, color: scheme.primary),
                    const SizedBox(height: 12),
                    Text('Chưa có danh sách ứng dụng', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Mở app Quản lý trẻ em trên máy của con (đã cấp quyền Truy cập dữ liệu sử dụng) '
                      'để gửi danh sách ứng dụng lên.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          }
          final pending = installed.where((a) => a.status == AppStatus.pending).toList();
          final q = _query.trim().toLowerCase();
          final visible = installed
              .where(_filter.matches)
              .where((a) => q.isEmpty || a.appName.toLowerCase().contains(q) || a.packageName.contains(q))
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!canEdit)
                Card(
                  color: scheme.secondaryContainer,
                  child: ListTile(
                    leading: Icon(Icons.visibility_outlined, color: scheme.onSecondaryContainer),
                    title: Text(
                      'Bạn có quyền “Chỉ xem”.',
                      style: TextStyle(color: scheme.onSecondaryContainer),
                    ),
                  ),
                ),
              if (pending.isNotEmpty && canEdit) ...[
                Card(
                  color: scheme.tertiaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${pending.length} ứng dụng mới chờ duyệt',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onTertiaryContainer,
                          ),
                        ),
                        for (final app in pending)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: AppIconView(app: app),
                            title: Text(app.appName),
                            subtitle: Text(app.category.label),
                            trailing: Wrap(
                              spacing: 4,
                              children: [
                                IconButton(
                                  tooltip: 'Chặn',
                                  onPressed: () => _update(app, status: AppStatus.blocked),
                                  icon: Icon(Icons.block_rounded, color: scheme.error),
                                ),
                                IconButton.filled(
                                  tooltip: 'Cho phép',
                                  onPressed: () => _update(app, status: AppStatus.allowed),
                                  icon: const Icon(Icons.check_rounded),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Tìm ứng dụng',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final f in _AppFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('${f.label} (${installed.where(f.matches).length})'),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Không có ứng dụng nào phù hợp.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              for (final app in visible)
                Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    leading: AppIconView(app: app),
                    title: Text(app.appName, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(_subtitle(app), maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => _openDetail(app, canEdit),
                    trailing: app.alwaysAllowed
                        ? Tooltip(
                            message: 'Luôn được phép',
                            child: Icon(Icons.verified_rounded, color: scheme.primary),
                          )
                        : Switch(
                            value: app.status == AppStatus.allowed,
                            onChanged: canEdit
                                ? (on) => _update(app, status: on ? AppStatus.allowed : AppStatus.blocked)
                                : null,
                          ),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Tắt công tắc = chặn app. App “luôn được phép” vẫn dùng được cả khi hết giờ và trong giờ ngủ/học. '
                'Nhóm được tự phân loại, chạm vào app để sửa.',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _subtitle(ManagedApp app) {
    final parts = [
      app.category.label,
      if (app.status != AppStatus.allowed) app.status.label,
      if (app.dailyLimitMinutes != null) 'Tối đa ${durationText(Duration(minutes: app.dailyLimitMinutes!))}/ngày',
    ];
    return parts.join(' · ');
  }
}

/// Icon thật của app (PNG nhỏ máy trẻ gửi lên), nếu không có thì icon theo nhóm.
class AppIconView extends StatelessWidget {
  const AppIconView({super.key, required this.app, this.size = 40});

  final ManagedApp app;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
      child: Icon(app.category.icon, size: size * 0.55, color: scheme.onSurfaceVariant),
    );
    final bytes = app.icon;
    final image = bytes == null || bytes.isEmpty
        ? fallback
        : ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              bytes,
              width: size,
              height: size,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback,
            ),
          );
    return app.status == AppStatus.allowed || app.alwaysAllowed
        ? image
        : Opacity(opacity: 0.45, child: image);
  }
}

typedef _UpdateApp = Future<void> Function(
  ManagedApp app, {
  AppStatus? status,
  bool? alwaysAllowed,
  int? limit,
  bool clearLimit,
  AppCategory? category,
});

class _AppDetailSheet extends ConsumerWidget {
  const _AppDetailSheet({
    required this.childId,
    required this.packageName,
    required this.canEdit,
    required this.onUpdate,
  });

  final String childId;
  final String packageName;
  final bool canEdit;
  final _UpdateApp onUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Theo dõi realtime để công tắc cập nhật ngay sau khi lưu
    final app = ref
        .watch(managedAppsProvider(childId))
        .value
        ?.where((a) => a.packageName == packageName)
        .firstOrNull;
    if (app == null) return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
    final limit = app.dailyLimitMinutes;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIconView(app: app, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.appName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Text(app.packageName, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Nhóm', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in AppCategory.values)
                  ChoiceChip(
                    avatar: Icon(c.icon, size: 18),
                    label: Text(c.label),
                    selected: app.category == c,
                    onSelected: canEdit ? (_) => onUpdate(app, category: c) : null,
                  ),
              ],
            ),
            if (app.categoryOverride != null && app.categoryOverride != app.autoCategory)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Tự phân loại: ${app.autoCategory.label}', style: theme.textTheme.bodySmall),
              ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Cho phép dùng'),
              subtitle: Text(app.status == AppStatus.pending ? 'App mới - đang chờ bạn duyệt' : app.status.label),
              value: app.status == AppStatus.allowed,
              onChanged: canEdit ? (on) => onUpdate(app, status: on ? AppStatus.allowed : AppStatus.blocked) : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Luôn được phép'),
              subtitle: const Text('Không tính vào giới hạn, dùng được cả giờ ngủ/học (ví dụ: Điện thoại, từ điển)'),
              value: app.alwaysAllowed,
              onChanged: canEdit
                  ? (on) => onUpdate(app, alwaysAllowed: on, status: on ? AppStatus.allowed : null)
                  : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Giới hạn riêng mỗi ngày'),
              subtitle: Text(limit == null ? 'Theo giới hạn chung' : 'Tối đa ${durationText(Duration(minutes: limit))}'),
              value: limit != null,
              onChanged: canEdit && !app.alwaysAllowed
                  ? (on) => on ? onUpdate(app, limit: 30) : onUpdate(app, clearLimit: true)
                  : null,
            ),
            if (limit != null)
              _LimitSlider(
                key: ValueKey(limit),
                initial: limit,
                enabled: canEdit && !app.alwaysAllowed,
                onCommit: (v) => onUpdate(app, limit: v),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kéo thả xong mới lưu (tránh ghi Firestore liên tục khi đang kéo).
class _LimitSlider extends StatefulWidget {
  const _LimitSlider({super.key, required this.initial, required this.enabled, required this.onCommit});

  final int initial;
  final bool enabled;
  final ValueChanged<int> onCommit;

  @override
  State<_LimitSlider> createState() => _LimitSliderState();
}

class _LimitSliderState extends State<_LimitSlider> {
  late double _value = widget.initial.clamp(5, 240).toDouble();

  @override
  Widget build(BuildContext context) {
    final label = durationText(Duration(minutes: _value.round()));
    return Row(
      children: [
        SizedBox(width: 110, child: Text(label)),
        Expanded(
          child: Slider(
            value: _value,
            min: 5,
            max: 240,
            divisions: 47,
            label: label,
            onChanged: widget.enabled ? (v) => setState(() => _value = v) : null,
            onChangeEnd: widget.enabled ? (v) => widget.onCommit(v.round()) : null,
          ),
        ),
      ],
    );
  }
}
