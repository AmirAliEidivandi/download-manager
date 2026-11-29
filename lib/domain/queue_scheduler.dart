import 'app_settings.dart';
import 'download_status.dart';
import 'download_task.dart';

class QueuePlan {
  const QueuePlan({
    required this.tasks,
    required this.toStart,
    required this.toStop,
  });

  final List<DownloadTask> tasks;
  final List<String> toStart;
  final List<String> toStop;
}

class QueueScheduler {
  QueuePlan reconcileStartup(
    List<DownloadTask> tasks,
    int maxConcurrent,
    DateTime now,
  ) {
    final requeued = [
      for (final task in tasks)
        if (task.status == DownloadStatus.downloading)
          task.copyWith(status: DownloadStatus.queued, updatedAt: now)
        else
          task,
    ];
    return _fill(requeued, clampConcurrent(maxConcurrent), now, const []);
  }

  QueuePlan pause(
    List<DownloadTask> tasks,
    String id,
    int maxConcurrent,
    DateTime now,
  ) {
    var stopped = false;
    final updated = [
      for (final task in tasks)
        if (task.id == id && task.status == DownloadStatus.downloading)
          _paused(task, now, onStop: () => stopped = true)
        else
          task,
    ];
    return _fill(
      updated,
      clampConcurrent(maxConcurrent),
      now,
      stopped ? [id] : const [],
    );
  }

  QueuePlan resume(
    List<DownloadTask> tasks,
    String id,
    int maxConcurrent,
    DateTime now,
  ) {
    final updated = [
      for (final task in tasks)
        if (task.id == id &&
            (task.status == DownloadStatus.paused ||
                task.status == DownloadStatus.failed))
          task.copyWith(
            status: DownloadStatus.queued,
            errorMessage: null,
            updatedAt: now,
          )
        else
          task,
    ];
    return _fill(updated, clampConcurrent(maxConcurrent), now, const []);
  }

  QueuePlan retry(
    List<DownloadTask> tasks,
    String id,
    int maxConcurrent,
    DateTime now,
  ) {
    return resume(tasks, id, maxConcurrent, now);
  }

  QueuePlan complete(
    List<DownloadTask> tasks,
    String id,
    int maxConcurrent,
    DateTime now,
  ) {
    final updated = [
      for (final task in tasks)
        if (task.id == id)
          task.copyWith(
            status: DownloadStatus.completed,
            errorMessage: null,
            updatedAt: now,
          )
        else
          task,
    ];
    return _fill(updated, clampConcurrent(maxConcurrent), now, const []);
  }

  QueuePlan fail(
    List<DownloadTask> tasks,
    String id,
    String errorMessage,
    int maxConcurrent,
    DateTime now,
  ) {
    final updated = [
      for (final task in tasks)
        if (task.id == id)
          task.copyWith(
            status: DownloadStatus.failed,
            errorMessage: errorMessage,
            updatedAt: now,
          )
        else
          task,
    ];
    return _fill(updated, clampConcurrent(maxConcurrent), now, const []);
  }

  QueuePlan cancel(
    List<DownloadTask> tasks,
    String id,
    int maxConcurrent,
    DateTime now,
  ) {
    final current = tasks.where((task) => task.id == id).firstOrNull;
    final remaining = tasks.where((task) => task.id != id).toList();
    final stopped = current?.status == DownloadStatus.downloading;
    return _fill(
      remaining,
      clampConcurrent(maxConcurrent),
      now,
      stopped ? [id] : const [],
    );
  }

  QueuePlan fill(List<DownloadTask> tasks, int maxConcurrent, DateTime now) {
    return _fill(tasks, clampConcurrent(maxConcurrent), now, const []);
  }

  DownloadTask _paused(
    DownloadTask task,
    DateTime now, {
    required void Function() onStop,
  }) {
    onStop();
    return task.copyWith(status: DownloadStatus.paused, updatedAt: now);
  }

  QueuePlan _fill(
    List<DownloadTask> tasks,
    int maxConcurrent,
    DateTime now,
    List<String> toStop,
  ) {
    final active = tasks
        .where((task) => task.status == DownloadStatus.downloading)
        .length;
    final slots = maxConcurrent - active;
    if (slots <= 0) {
      return QueuePlan(tasks: tasks, toStart: const [], toStop: toStop);
    }
    final queued =
        tasks.where((task) => task.status == DownloadStatus.queued).toList()
          ..sort((a, b) {
            final byTime = a.createdAt.compareTo(b.createdAt);
            if (byTime != 0) return byTime;
            return a.id.compareTo(b.id);
          });
    final starting = queued.take(slots).map((task) => task.id).toList();
    final startIds = starting.toSet();
    final updated = [
      for (final task in tasks)
        if (startIds.contains(task.id))
          task.copyWith(
            status: DownloadStatus.downloading,
            errorMessage: null,
            updatedAt: now,
          )
        else
          task,
    ];
    return QueuePlan(tasks: updated, toStart: starting, toStop: toStop);
  }
}
