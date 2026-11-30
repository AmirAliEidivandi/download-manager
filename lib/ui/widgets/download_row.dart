import 'package:material_ui/material_ui.dart';

import '../../domain/download_status.dart';
import '../../domain/download_task.dart';
import '../../download_controller.dart';
import '../strings.dart';
import '../theme.dart';
import 'transfer_bar.dart';

class DownloadRow extends StatelessWidget {
  const DownloadRow({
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
    final gutter = pageGutter(context);
    final percent = percentLabel(task, copy);
    final tone = statusColor(task.status);
    final reorderIndex = this.reorderIndex;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          gutter,
          AppSpace.s12,
          gutter,
          AppSpace.s8,
        ),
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
                      height: 1.35,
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
                      fontSize: 20,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: tone,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpace.s4),
            Text(
              copy.statusText(task.status),
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: tone,
              ),
            ),
            if (task.errorMessage != null) ...[
              const SizedBox(height: AppSpace.s4),
              Text(
                copy.errorText(task.errorMessage),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: AppSpace.s8),
            TransferBar(value: transferValue(task), color: tone),
            const SizedBox(height: AppSpace.s8),
            Wrap(
              spacing: AppSpace.s12,
              runSpacing: AppSpace.s4,
              children: [
                Text(
                  controller.progressLabel(task),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: AppColors.meta,
                  ),
                ),
                if (speed != null)
                  Text(
                    speed,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: AppColors.meta,
                    ),
                  ),
              ],
            ),
            Wrap(spacing: AppSpace.s8, children: _actions(context)),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final copy = controller.copy;
    final category = _action(
      controller.categoryName(task.categoryId),
      () => _pickCategory(context, copy),
    );
    switch (task.status) {
      case DownloadStatus.downloading:
        return [
          _action(copy.pause, () => controller.pause(task.id)),
          _action(copy.cancel, () => controller.cancel(task.id), danger: true),
          category,
        ];
      case DownloadStatus.queued:
      case DownloadStatus.paused:
        return [
          _action(copy.resume, () => controller.resume(task.id)),
          _action(copy.cancel, () => controller.cancel(task.id), danger: true),
          category,
        ];
      case DownloadStatus.failed:
        return [
          _action(copy.retry, () => controller.retry(task.id)),
          _action(copy.cancel, () => controller.cancel(task.id), danger: true),
          category,
        ];
      case DownloadStatus.completed:
        return [
          _action(copy.openFile, onOpen),
          _action(copy.showInFolder, onShow),
          _action(copy.delete, onDelete, danger: true),
          category,
        ];
      case DownloadStatus.canceled:
        return const [];
    }
  }

  Future<void> _pickCategory(BuildContext context, AppCopy copy) async {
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

  Widget _action(String label, VoidCallback onPressed, {bool danger = false}) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: danger ? AppColors.danger : AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s8),
        visualDensity: VisualDensity.standard,
      ),
      child: Text(label),
    );
  }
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

String? percentLabel(DownloadTask task, AppCopy copy) {
  if (task.status == DownloadStatus.completed) return copy.percent(100);
  final total = task.totalBytes;
  if (total == null || total <= 0) return null;
  final pct = ((task.bytesReceived / total) * 100).round().clamp(0, 100);
  return copy.percent(pct);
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
