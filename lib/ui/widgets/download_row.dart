import 'package:material_ui/material_ui.dart';

import '../../domain/download_status.dart';
import '../../domain/download_task.dart';
import '../../download_controller.dart';
import '../strings.dart';
import '../theme.dart';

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
    final knownTotal = task.totalBytes != null && task.totalBytes! > 0;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s16,
          vertical: AppSpace.s12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.fileName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(
              statusLabel(task.status),
              style: TextStyle(fontSize: 12, color: statusColor(task.status)),
            ),
            if (task.errorMessage != null) ...[
              const SizedBox(height: AppSpace.s4),
              Text(
                task.errorMessage!,
                style: const TextStyle(fontSize: 12, color: AppColors.danger),
              ),
            ],
            const SizedBox(height: AppSpace.s8),
            LinearProgressIndicator(
              minHeight: AppSpace.s4,
              value: knownTotal
                  ? (task.bytesReceived / task.totalBytes!).clamp(0, 1)
                  : null,
              backgroundColor: AppColors.hairline,
              color: AppColors.accent,
            ),
            const SizedBox(height: AppSpace.s8),
            Text(
              [controller.progressLabel(task), ?speed].join('  '),
              style: const TextStyle(fontSize: 12, color: AppColors.meta),
            ),
            const SizedBox(height: AppSpace.s4),
            Wrap(spacing: AppSpace.s4, children: _actions()),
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
        foregroundColor: danger ? AppColors.danger : AppColors.accent,
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 14),
      ),
      child: Text(label),
    );
  }
}
