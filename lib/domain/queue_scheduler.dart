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
            startedAt: task.status == DownloadStatus.failed
                ? null
                : task.startedAt,
            completedAt: null,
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
            completedAt: now,
            startedAt: task.startedAt ?? task.createdAt,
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
          ..sort(compareQueue);
    final starting = queued.take(slots).map((task) => task.id).toList();
    final startIds = starting.toSet();
    final updated = [
      for (final task in tasks)
        if (startIds.contains(task.id))
          task.copyWith(
            status: DownloadStatus.downloading,
            errorMessage: null,
            updatedAt: now,
            startedAt: task.startedAt ?? now,
          )
        else
          task,
    ];
    return QueuePlan(tasks: updated, toStart: starting, toStop: toStop);
  }
}

int compareQueue(DownloadTask a, DownloadTask b) {
  final byOrder = a.queueOrder.compareTo(b.queueOrder);
  if (byOrder != 0) return byOrder;
  final byTime = a.createdAt.compareTo(b.createdAt);
  if (byTime != 0) return byTime;
  return a.id.compareTo(b.id);
}

List<DownloadTask> arrangeVisible(List<DownloadTask> tasks) {
  final skeleton = [...tasks]
    ..sort((a, b) {
      final byTime = b.createdAt.compareTo(a.createdAt);
      if (byTime != 0) return byTime;
      return a.id.compareTo(b.id);
    });
  final queued =
      skeleton.where((task) => task.status == DownloadStatus.queued).toList()
        ..sort(compareQueue);
  var index = 0;
  return [
    for (final task in skeleton)
      if (task.status == DownloadStatus.queued) queued[index++] else task,
  ];
}

List<String>? queuedOrderAfterDrag({
  required List<DownloadTask> visible,
  required int oldIndex,
  required int newIndex,
}) {
  if (oldIndex < 0 || oldIndex >= visible.length) return null;
  final moving = visible[oldIndex];
  if (moving.status != DownloadStatus.queued) return null;
  var target = newIndex;
  final without = [...visible]..removeAt(oldIndex);
  if (target < 0) target = 0;
  if (target > without.length) target = without.length;
  var rank = 0;
  for (var index = 0; index < target; index++) {
    if (without[index].status == DownloadStatus.queued) rank++;
  }
  final ids = [
    for (final task in without)
      if (task.status == DownloadStatus.queued) task.id,
  ];
  if (rank > ids.length) rank = ids.length;
  ids.insert(rank, moving.id);
  return ids;
}

List<DownloadTask> reorderQueuedTasks(
  List<DownloadTask> tasks,
  List<String> visibleOrder,
) {
  final fifo =
      tasks.where((task) => task.status == DownloadStatus.queued).toList()
        ..sort(compareQueue);
  final known = {for (final task in fifo) task.id};
  final visible = <String>[];
  for (final id in visibleOrder) {
    if (known.contains(id) && !visible.contains(id)) visible.add(id);
  }
  final visibleSet = visible.toSet();
  var next = 0;
  final merged = <String>[
    for (final task in fifo)
      if (visibleSet.contains(task.id)) visible[next++] else task.id,
  ];
  final rank = {
    for (var index = 0; index < merged.length; index++) merged[index]: index,
  };
  return [
    for (final task in tasks)
      if (rank.containsKey(task.id))
        task.copyWith(queueOrder: rank[task.id]!)
      else
        task,
  ];
}
