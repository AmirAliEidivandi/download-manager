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
import '../widgets/transfer_bar.dart';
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
        final gutter = pageGutter(context);
        final nothingYet = !tasks.any(
          (task) => task.status != DownloadStatus.canceled,
        );
        return AppScaffold(
          title: Text(copy.appName),
          actions: [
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
          ],
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    gutter,
                    AppSpace.s4,
                    gutter,
                    AppSpace.s4,
                  ),
                  child: Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s4,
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
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    gutter,
                    0,
                    gutter,
                    AppSpace.s4,
                  ),
                  child: Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s4,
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
                const Divider(),
                Expanded(
                  child: visible.isEmpty
                      ? _EmptyDownloads(
                          message: nothingYet ? copy.empty : copy.filterEmpty,
                          hint: nothingYet ? copy.emptyHint : null,
                          action: copy.addFromClipboard,
                          onAdd: () => showAddSheet(context, widget.controller),
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.only(bottom: AppSpace.s16),
                          buildDefaultDragHandles: false,
                          itemCount: visible.length,
                          onReorderItem: _reorder,
                          proxyDecorator: (child, index, animation) {
                            return Material(
                              color: AppColors.sheet,
                              elevation: 0,
                              child: child,
                            );
                          },
                          itemBuilder: (context, index) {
                            final task = visible[index];
                            return DownloadRow(
                              key: ValueKey(task.id),
                              task: task,
                              controller: widget.controller,
                              reorderIndex: task.status == DownloadStatus.queued
                                  ? index
                                  : null,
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

  void _reorder(int oldIndex, int newIndex) {
    final order = queuedOrderAfterDrag(
      visible: _visible(widget.controller.tasks),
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
    final color = selected ? AppColors.ink : AppColors.meta;
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: onSelected,
        style: TextButton.styleFrom(
          foregroundColor: color,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.ink : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s4),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                height: 1.3,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ),
        ),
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
            const SizedBox(
              width: 112,
              child: TransferBar(value: 0, color: AppColors.active),
            ),
            const SizedBox(height: AppSpace.s16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: AppSpace.s8),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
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
