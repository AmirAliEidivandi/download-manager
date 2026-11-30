import 'package:material_ui/material_ui.dart';

import '../../domain/download_status.dart';
import '../../domain/download_task.dart';
import '../../download_controller.dart';
import '../strings.dart';
import '../theme.dart';
import 'transfer_bar.dart';

class DownloadHero extends StatelessWidget {
  const DownloadHero({
    super.key,
    required this.task,
    required this.controller,
    required this.onOpen,
    required this.onShow,
    required this.onDelete,
  });

  final DownloadTask task;
  final DownloadController controller;
  final VoidCallback onOpen;
  final VoidCallback onShow;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final copy = controller.copy;
    final percent = percentValue(task);
    final speed = controller.speedLabel(task.id);
    final time = controller.timeLabel(task);
    final gutter = pageGutter(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.panel,
        border: Border(bottom: BorderSide(color: AppColors.brass, width: 3)),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(gutter, 14, gutter, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.fileName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            if (percent != null) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    copy.digits('$percent'),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 64,
                      height: 0.95,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brass,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    copy.percentWord,
                    style: const TextStyle(fontSize: 16, color: AppColors.meta),
                  ),
                ],
              ),
            ],
            if (speed != null) ...[
              const SizedBox(height: 2),
              Text(
                speed,
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brass,
                ),
              ),
            ],
            if (time != null) ...[
              const SizedBox(height: 4),
              Text(
                time,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: time == copy.estimating
                      ? AppColors.meta
                      : AppColors.brass,
                ),
              ),
            ],
            const SizedBox(height: 12),
            TransferBar(
              value: transferValue(task),
              color: transferColor(task.status),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s4,
              children: taskActions(
                task: task,
                controller: controller,
                onOpen: onOpen,
                onShow: onShow,
                onDelete: onDelete,
                onCategory: () => pickTaskCategory(context, task, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DownloadEntry extends StatelessWidget {
  const DownloadEntry({
    super.key,
    required this.task,
    required this.controller,
    required this.onOpen,
    required this.onShow,
    required this.onDelete,
    this.reorderIndex,
  });

  final DownloadTask task;
  final DownloadController controller;
  final VoidCallback onOpen;
  final VoidCallback onShow;
  final VoidCallback onDelete;
  final int? reorderIndex;

  @override
  Widget build(BuildContext context) {
    final copy = controller.copy;
    final speed = controller.speedLabel(task.id);
    final time = controller.timeLabel(task);
    final gutter = pageGutter(context);
    final percent = percentLabel(task, copy);
    final tone = statusColor(task.status);
    final reorderIndex = this.reorderIndex;
    final finished = time != null && task.status == DownloadStatus.completed;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(gutter, 9, gutter, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (reorderIndex != null) ...[
                  ReorderableDragStartListener(
                    index: reorderIndex,
                    child: Tooltip(
                      message: copy.reorder,
                      child: const Icon(
                        Icons.drag_handle,
                        color: AppColors.meta,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s8),
                ],
                Expanded(
                  child: Text(
                    task.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                if (percent != null) ...[
                  const SizedBox(width: AppSpace.s12),
                  Text(
                    percent,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: task.status == DownloadStatus.failed
                          ? AppColors.danger
                          : AppColors.brass,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Wrap(
              spacing: 14,
              runSpacing: 2,
              children: [
                Text(
                  finished ? time : copy.statusText(task.status),
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    fontWeight: task.status == DownloadStatus.downloading
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: finished ? AppColors.meta : tone,
                  ),
                ),
                Text(
                  controller.categoryName(task.categoryId),
                  style: const TextStyle(fontSize: 16, color: AppColors.meta),
                ),
                Text(
                  controller.progressLabel(task),
                  style: const TextStyle(fontSize: 16, color: AppColors.meta),
                ),
                if (speed != null)
                  Text(
                    speed,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brass,
                    ),
                  ),
                if (time != null && !finished)
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: time == copy.estimating
                          ? AppColors.meta
                          : AppColors.brass,
                    ),
                  ),
              ],
            ),
            if (task.errorMessage != null) ...[
              const SizedBox(height: 2),
              Text(
                copy.errorText(task.errorMessage),
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: 6),
            TransferBar(
              value: transferValue(task),
              color: transferColor(task.status),
              height: 4,
            ),
            Wrap(
              spacing: AppSpace.s8,
              children: taskActions(
                task: task,
                controller: controller,
                onOpen: onOpen,
                onShow: onShow,
                onDelete: onDelete,
                onCategory: () => pickTaskCategory(context, task, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DownloadTableRow extends StatelessWidget {
  const DownloadTableRow({
    super.key,
    required this.task,
    required this.controller,
    required this.onOpen,
    required this.onShow,
    required this.onDelete,
    this.reorderIndex,
  });

  final DownloadTask task;
  final DownloadController controller;
  final VoidCallback onOpen;
  final VoidCallback onShow;
  final VoidCallback onDelete;
  final int? reorderIndex;

  @override
  Widget build(BuildContext context) {
    final copy = controller.copy;
    final speed = controller.speedLabel(task.id);
    final time = controller.timeLabel(task);
    final tone = statusColor(task.status);
    final reorderIndex = this.reorderIndex;
    final failed = task.status == DownloadStatus.failed;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  if (reorderIndex != null) ...[
                    ReorderableDragStartListener(
                      index: reorderIndex,
                      child: Tooltip(
                        message: copy.reorder,
                        child: const Icon(
                          Icons.drag_handle,
                          color: AppColors.meta,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      task.fileName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 108,
              child: Text(
                copy.statusText(task.status),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: task.status == DownloadStatus.downloading
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: tone,
                ),
              ),
            ),
            SizedBox(
              width: 72,
              child: TransferBar(
                value: transferValue(task),
                color: transferColor(task.status),
                height: 4,
              ),
            ),
            SizedBox(
              width: 132,
              child: Text(
                controller.progressLabel(task),
                style: const TextStyle(fontSize: 15, color: AppColors.ink),
              ),
            ),
            SizedBox(
              width: 120,
              child: Text(
                failed ? copy.errorText(task.errorMessage) : (speed ?? ''),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: failed ? AppColors.danger : AppColors.brass,
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                time ?? '',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: time == copy.estimating
                      ? AppColors.meta
                      : AppColors.ink,
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Wrap(
                spacing: 4,
                children: taskActions(
                  task: task,
                  controller: controller,
                  onOpen: onOpen,
                  onShow: onShow,
                  onDelete: onDelete,
                  onCategory: () => pickTaskCategory(context, task, controller),
                  compact: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DownloadTableHeader extends StatelessWidget {
  const DownloadTableHeader({super.key, required this.copy});

  final AppCopy copy;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 14, color: AppColors.meta);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(flex: 5, child: Text(copy.columnName, style: style)),
            SizedBox(width: 108, child: Text(copy.columnStatus, style: style)),
            SizedBox(width: 72, child: Text(copy.columnProgress, style: style)),
            SizedBox(width: 132, child: Text(copy.columnSize, style: style)),
            SizedBox(width: 120, child: Text(copy.columnSpeed, style: style)),
            Expanded(flex: 4, child: Text(copy.columnTime, style: style)),
            Expanded(flex: 4, child: Text(copy.columnAction, style: style)),
          ],
        ),
      ),
    );
  }
}

List<Widget> taskActions({
  required DownloadTask task,
  required DownloadController controller,
  required VoidCallback onOpen,
  required VoidCallback onShow,
  required VoidCallback onDelete,
  required VoidCallback onCategory,
  bool compact = false,
}) {
  final copy = controller.copy;
  final category = _action(
    controller.categoryName(task.categoryId),
    onCategory,
    compact: compact,
  );
  switch (task.status) {
    case DownloadStatus.downloading:
      return [
        _action(copy.pause, () => controller.pause(task.id), compact: compact),
        _action(
          copy.cancel,
          () => controller.cancel(task.id),
          danger: true,
          compact: compact,
        ),
        category,
      ];
    case DownloadStatus.queued:
    case DownloadStatus.paused:
      return [
        _action(
          copy.resume,
          () => controller.resume(task.id),
          compact: compact,
        ),
        _action(
          copy.cancel,
          () => controller.cancel(task.id),
          danger: true,
          compact: compact,
        ),
        category,
      ];
    case DownloadStatus.failed:
      return [
        _action(copy.retry, () => controller.retry(task.id), compact: compact),
        _action(
          copy.cancel,
          () => controller.cancel(task.id),
          danger: true,
          compact: compact,
        ),
        category,
      ];
    case DownloadStatus.completed:
      return [
        _action(copy.openFile, onOpen, compact: compact),
        _action(copy.showInFolder, onShow, compact: compact),
        _action(copy.delete, onDelete, danger: true, compact: compact),
        category,
      ];
    case DownloadStatus.canceled:
      return const [];
  }
}

Future<void> pickTaskCategory(
  BuildContext context,
  DownloadTask task,
  DownloadController controller,
) async {
  final copy = controller.copy;
  final selected = await showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(copy.category),
        content: Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            for (final category in controller.categories)
              _CategoryChoice(
                label: category.name,
                selected: category.id == task.categoryId,
                onSelected: () => Navigator.pop(context, category.id),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(copy.dismiss),
          ),
        ],
      );
    },
  );
  if (selected == null) return;
  await controller.setTaskCategory(task.id, selected);
}

Widget _action(
  String label,
  VoidCallback onPressed, {
  bool danger = false,
  bool compact = false,
}) {
  return TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: danger ? AppColors.danger : AppColors.ink,
      minimumSize: Size(compact ? 0 : 44, 44),
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
    ),
    child: Text(label),
  );
}

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final child = Text(label);
    final button = selected
        ? FilledButton(onPressed: onSelected, child: child)
        : OutlinedButton(onPressed: onSelected, child: child);
    return Semantics(selected: selected, child: button);
  }
}

int? percentValue(DownloadTask task) {
  if (task.status == DownloadStatus.completed) return 100;
  final total = task.totalBytes;
  if (total == null || total <= 0) return null;
  return ((task.bytesReceived / total) * 100).round().clamp(0, 100);
}

String? percentLabel(DownloadTask task, AppCopy copy) {
  final value = percentValue(task);
  if (value == null) return null;
  return copy.percent(value);
}

double? transferValue(DownloadTask task) {
  if (task.status == DownloadStatus.completed) return 1;
  final total = task.totalBytes;
  if (total != null && total > 0) {
    return (task.bytesReceived / total).clamp(0, 1).toDouble();
  }
  if (task.status == DownloadStatus.downloading) return null;
  return 0;
}
