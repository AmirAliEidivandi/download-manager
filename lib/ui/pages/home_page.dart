import 'package:material_ui/material_ui.dart';

import '../../domain/download_status.dart';
import '../../domain/download_task.dart';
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final tasks = widget.controller.tasks;
        final visible = _visible(tasks);
        final gutter = pageGutter(context);
        final nothingYet = !tasks.any(
          (task) => task.status != DownloadStatus.canceled,
        );
        return AppScaffold(
          title: const Text(Fa.appName),
          actions: [
            IconButton(
              tooltip: Fa.add,
              onPressed: () => showAddSheet(context, widget.controller),
              icon: const Icon(Icons.add),
            ),
            IconButton(
              tooltip: Fa.settings,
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
                          label: _filterLabel(filter),
                          selected: _filter == filter,
                          onSelected: () => setState(() => _filter = filter),
                        ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: visible.isEmpty
                      ? _EmptyDownloads(
                          message: nothingYet ? Fa.empty : Fa.filterEmpty,
                          hint: nothingYet ? Fa.emptyHint : null,
                          onAdd: () => showAddSheet(context, widget.controller),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: AppSpace.s16),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final task = visible[index];
                            return DownloadRow(
                              key: ValueKey(task.id),
                              task: task,
                              controller: widget.controller,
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

  List<DownloadTask> _visible(List<DownloadTask> tasks) {
    final filtered = tasks.where((task) {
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
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  String _filterLabel(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return Fa.all;
      case TaskFilter.downloading:
        return Fa.downloading;
      case TaskFilter.queued:
        return Fa.queued;
      case TaskFilter.completed:
        return Fa.completed;
      case TaskFilter.failed:
        return Fa.failed;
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
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(Fa.missingFile)));
  }

  Future<void> _delete(DownloadTask task) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(Fa.deleteTitle),
          content: const Text(Fa.deleteQuestion),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'cancel'),
              child: const Text(Fa.dismiss),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'row'),
              child: const Text(Fa.deleteRowOnly),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'file'),
              child: const Text(Fa.deleteFile),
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
    this.hint,
  });

  final String message;
  final String? hint;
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
            FilledButton(
              onPressed: onAdd,
              child: const Text(Fa.addFromClipboard),
            ),
          ],
        ),
      ),
    );
  }
}
