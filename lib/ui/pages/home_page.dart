import 'package:material_ui/material_ui.dart';

import '../../domain/download_status.dart';
import '../../domain/download_task.dart';
import '../../download_controller.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/add_sheet.dart';
import '../widgets/download_row.dart';
import 'settings_page.dart';

enum TaskFilter { all, downloading, queued, completed, failed }

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});

  final DownloadController controller;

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
        final visible = _visible(widget.controller.tasks);
        return Scaffold(
          appBar: AppBar(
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
                      builder: (context) =>
                          SettingsPage(controller: widget.controller),
                    ),
                  );
                },
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16),
                child: Wrap(
                  spacing: AppSpace.s8,
                  children: [
                    for (final filter in TaskFilter.values)
                      ChoiceChip(
                        label: Text(_filterLabel(filter)),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.s8),
              Expanded(
                child: visible.isEmpty
                    ? _EmptyDownloads(
                        onAdd: () => showAddSheet(context, widget.controller),
                      )
                    : ListView.builder(
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final task = visible[index];
                          return DownloadRow(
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(Fa.missingFile)),
    );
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

class _EmptyDownloads extends StatelessWidget {
  const _EmptyDownloads({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(Fa.empty, style: TextStyle(fontSize: 14)),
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
