import 'package:material_ui/material_ui.dart';

import '../../domain/byte_format.dart';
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
  });

  final DownloadTask task;
  final DownloadController controller;
  final VoidCallback onOpen;
  final VoidCallback onShow;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final speed = controller.speedLabel(task.id);
    final gutter = pageGutter(context);
    final percent = percentLabel(task);
    final tone = statusColor(task.status);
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
              statusLabel(task.status),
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
                task.errorMessage!,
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
            Wrap(spacing: AppSpace.s8, children: _actions()),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions() {
    switch (task.status) {
      case DownloadStatus.downloading:
        return [
          _action(Fa.pause, () => controller.pause(task.id)),
          _action(Fa.cancel, () => controller.cancel(task.id), danger: true),
        ];
      case DownloadStatus.queued:
      case DownloadStatus.paused:
        return [
          _action(Fa.resume, () => controller.resume(task.id)),
          _action(Fa.cancel, () => controller.cancel(task.id), danger: true),
        ];
      case DownloadStatus.failed:
        return [
          _action(Fa.retry, () => controller.retry(task.id)),
          _action(Fa.cancel, () => controller.cancel(task.id), danger: true),
        ];
      case DownloadStatus.completed:
        return [
          _action(Fa.openFile, onOpen),
          _action(Fa.showInFolder, onShow),
          _action(Fa.delete, onDelete, danger: true),
        ];
      case DownloadStatus.canceled:
        return const [];
    }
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

String? percentLabel(DownloadTask task) {
  if (task.status == DownloadStatus.completed) {
    return '${toPersianDigits('100')}٪';
  }
  final total = task.totalBytes;
  if (total == null || total <= 0) return null;
  final pct = ((task.bytesReceived / total) * 100).round().clamp(0, 100);
  return '${toPersianDigits('$pct')}٪';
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
