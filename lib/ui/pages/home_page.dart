import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/download_status.dart';
import '../../domain/download_task.dart';
import '../../domain/queue_scheduler.dart';
import '../../download_controller.dart';
import '../../nearby/nearby_controller.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/add_sheet.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/download_row.dart';
import 'settings_page.dart';

enum TaskFilter { all, downloading, queued, completed, failed }

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller, this.nearby});

  final DownloadController controller;
  final NearbyController? nearby;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TaskFilter _filter = TaskFilter.all;
  String? _categoryId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final copy = widget.controller.copy;
        final tasks = widget.controller.tasks;
        final visible = _visible(tasks);
        final wide = isWideHome(context);
        final hero = wide ? null : _heroOf(visible);
        final rows = [
          for (final task in visible)
            if (hero == null || task.id != hero.id) task,
        ];
        final gutter = pageGutter(context);
        final nothingYet = !tasks.any(
          (task) => task.status != DownloadStatus.canceled,
        );
        final barActions = _barActions(context, copy, wide);
        return AppScaffold(
          columnWidth: wide ? 1080 : AppScaffold.maxWidth,
          title: Text(copy.appName),
          actions: wide ? const [] : barActions,
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                if (wide)
                  _DeskToolbar(
                    copy: copy,
                    speed: widget.controller.totalSpeedLabel(),
                    actions: barActions,
                  ),
                if (hero != null)
                  DownloadHero(
                    task: hero,
                    controller: widget.controller,
                    onOpen: () => _open(hero),
                    onShow: () => _show(hero),
                    onDelete: () => _delete(hero),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    gutter,
                    10,
                    gutter,
                    4,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(
                      spacing: 0,
                      runSpacing: 0,
                      children: [
                        for (final filter in TaskFilter.values)
                          _FilterButton(
                            label: _filterLabel(filter, copy),
                            selected: _filter == filter,
                            onSelected: () => setState(() => _filter = filter),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(gutter, 0, gutter, 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(
                      spacing: 0,
                      runSpacing: 0,
                      children: [
                        _FilterButton(
                          label: copy.allCategories,
                          selected: _activeCategoryId == null,
                          onSelected: () => setState(() => _categoryId = null),
                        ),
                        for (final category in widget.controller.categories)
                          _FilterButton(
                            label: category.name,
                            selected: _activeCategoryId == category.id,
                            onSelected: () =>
                                setState(() => _categoryId = category.id),
                          ),
                      ],
                    ),
                  ),
                ),
                if (wide && rows.isNotEmpty) DownloadTableHeader(copy: copy),
                Expanded(
                  child: rows.isEmpty
                      ? hero != null
                            ? const SizedBox.shrink()
                            : _EmptyDownloads(
                                message: nothingYet
                                    ? copy.empty
                                    : copy.filterEmpty,
                                hint: nothingYet ? copy.emptyHint : null,
                                action: copy.addFromClipboard,
                                onAdd: () =>
                                    showAddSheet(context, widget.controller),
                              )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.only(bottom: AppSpace.s16),
                          buildDefaultDragHandles: false,
                          itemCount: rows.length,
                          onReorderItem: (oldIndex, newIndex) =>
                              _reorder(rows, oldIndex, newIndex),
                          proxyDecorator: (child, index, animation) {
                            return Material(
                              color: AppColors.panel,
                              elevation: 0,
                              child: child,
                            );
                          },
                          itemBuilder: (context, index) {
                            final task = rows[index];
                            final reorderIndex =
                                task.status == DownloadStatus.queued
                                ? index
                                : null;
                            if (wide) {
                              return DownloadTableRow(
                                key: ValueKey(task.id),
                                task: task,
                                controller: widget.controller,
                                reorderIndex: reorderIndex,
                                onOpen: () => _open(task),
                                onShow: () => _show(task),
                                onDelete: () => _delete(task),
                              );
                            }
                            return DownloadEntry(
                              key: ValueKey(task.id),
                              task: task,
                              controller: widget.controller,
                              reorderIndex: reorderIndex,
                              onOpen: () => _open(task),
                              onShow: () => _show(task),
                              onDelete: () => _delete(task),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _barActions(BuildContext context, AppCopy copy, bool wide) {
    return [
      if (wide)
        Tooltip(
          message: copy.add,
          child: OutlinedButton(
            onPressed: () => showAddSheet(context, widget.controller),
            child: Text(copy.add),
          ),
        )
      else
        IconButton(
          tooltip: copy.add,
          onPressed: () => showAddSheet(context, widget.controller),
          icon: const Icon(Icons.add),
        ),
      IconButton(
        tooltip: copy.settings,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => SettingsPage(
                controller: widget.controller,
                nearby: widget.nearby,
              ),
            ),
          );
        },
        icon: const Icon(Icons.settings_outlined),
      ),
    ];
  }

  String? get _activeCategoryId {
    final selected = _categoryId;
    if (selected == null) return null;
    for (final category in widget.controller.categories) {
      if (category.id == selected) return selected;
    }
    return null;
  }

  List<DownloadTask> _visible(List<DownloadTask> tasks) {
    final categoryId = _activeCategoryId;
    final filtered = tasks.where((task) {
      if (categoryId != null && task.categoryId != categoryId) return false;
      switch (_filter) {
        case TaskFilter.all:
          return task.status != DownloadStatus.canceled;
        case TaskFilter.downloading:
          return task.status == DownloadStatus.downloading;
        case TaskFilter.queued:
          return task.status == DownloadStatus.queued;
        case TaskFilter.completed:
          return task.status == DownloadStatus.completed;
        case TaskFilter.failed:
          return task.status == DownloadStatus.failed;
      }
    }).toList();
    return arrangeVisible(filtered);
  }

  DownloadTask? _heroOf(List<DownloadTask> visible) {
    for (final task in visible) {
      if (task.status == DownloadStatus.downloading) return task;
    }
    return null;
  }

  void _reorder(List<DownloadTask> rows, int oldIndex, int newIndex) {
    final order = queuedOrderAfterDrag(
      visible: rows,
      oldIndex: oldIndex,
      newIndex: newIndex,
    );
    if (order == null) return;
    unawaited(widget.controller.reorderQueued(order));
  }

  String _filterLabel(TaskFilter filter, AppCopy copy) {
    switch (filter) {
      case TaskFilter.all:
        return copy.all;
      case TaskFilter.downloading:
        return copy.downloading;
      case TaskFilter.queued:
        return copy.queued;
      case TaskFilter.completed:
        return copy.completed;
      case TaskFilter.failed:
        return copy.failed;
    }
  }

  Future<void> _open(DownloadTask task) async {
    try {
      await widget.controller.openTask(task);
    } on Object {
      _missing();
    }
  }

  Future<void> _show(DownloadTask task) async {
    try {
      await widget.controller.showTask(task);
    } on Object {
      _missing();
    }
  }

  void _missing() {
    if (!mounted) return;
    final copy = widget.controller.copy;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(copy.missingFile)));
  }

  Future<void> _delete(DownloadTask task) async {
    final copy = widget.controller.copy;
    final choice = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(copy.deleteTitle),
          content: Text(copy.deleteQuestion),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'cancel'),
              child: Text(copy.dismiss),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'row'),
              child: Text(copy.deleteRowOnly),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'file'),
              child: Text(copy.deleteFile),
            ),
          ],
        );
      },
    );
    if (choice == 'row' || choice == 'file') {
      await widget.controller.deleteCompleted(
        task.id,
        deleteFile: choice == 'file',
      );
    }
  }
}

class _DeskToolbar extends StatelessWidget {
  const _DeskToolbar({
    required this.copy,
    required this.speed,
    required this.actions,
  });

  final AppCopy copy;
  final String? speed;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final estimating = speed == copy.estimating;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.transferQueue,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (speed != null)
                  Text(
                    speed!,
                    style: TextStyle(
                      fontSize: estimating ? 16 : 22,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                      color: estimating ? AppColors.meta : AppColors.brass,
                    ),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: TextButton(
        onPressed: onSelected,
        style: TextButton.styleFrom(
          foregroundColor: selected ? AppColors.brassInk : AppColors.ink,
          backgroundColor: selected ? AppColors.brass : Colors.transparent,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 11),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const RoundedRectangleBorder(),
          side: BorderSide(color: selected ? AppColors.brass : AppColors.line),
          textStyle: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 16,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class _EmptyDownloads extends StatelessWidget {
  const _EmptyDownloads({
    required this.message,
    required this.onAdd,
    required this.action,
    this.hint,
  });

  final String message;
  final String? hint;
  final String action;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: AppSpace.s8),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppColors.meta,
                ),
              ),
            ],
            const SizedBox(height: AppSpace.s16),
            FilledButton(onPressed: onAdd, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
