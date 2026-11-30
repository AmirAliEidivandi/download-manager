import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:download_manager/domain/queue_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final scheduler = QueueScheduler();
  final now = DateTime.utc(2026, 11, 29, 12);

  DownloadTask task(
    String id,
    DownloadStatus status,
    DateTime created, {
    String url = 'https://example.com/file',
  }) {
    return DownloadTask(
      id: id,
      url: '$url/$id',
      fileName: '$id.bin',
      directory: 'path:C:/Downloads',
      status: status,
      bytesReceived: 10,
      totalBytes: 100,
      etag: '"e"',
      lastModified: 'Mon',
      resumable: true,
      errorMessage: status == DownloadStatus.failed ? 'خطا' : null,
      createdAt: created,
      updatedAt: created,
    );
  }

  test('startup requeues downloading tasks and keeps paused tasks', () {
    final tasks = [
      task('a', DownloadStatus.downloading, DateTime.utc(2026, 1, 2)),
      task('b', DownloadStatus.queued, DateTime.utc(2026, 1, 3)),
      task('c', DownloadStatus.paused, DateTime.utc(2026, 1, 1)),
      task('d', DownloadStatus.downloading, DateTime.utc(2026, 1, 4)),
    ];
    final plan = scheduler.reconcileStartup(tasks, 1, now);
    expect(plan.toStart, ['a']);
    expect(statusOf(plan, 'a'), DownloadStatus.downloading);
    expect(statusOf(plan, 'b'), DownloadStatus.queued);
    expect(statusOf(plan, 'c'), DownloadStatus.paused);
    expect(statusOf(plan, 'd'), DownloadStatus.queued);
    expect(
      plan.tasks.where((item) => item.status == DownloadStatus.downloading),
      hasLength(1),
    );
  });

  test('pause frees the slot for the oldest queued task', () {
    final tasks = [
      task('a', DownloadStatus.downloading, DateTime.utc(2026, 1, 1)),
      task('b', DownloadStatus.queued, DateTime.utc(2026, 1, 2)),
      task('c', DownloadStatus.queued, DateTime.utc(2026, 1, 3)),
    ];
    final plan = scheduler.pause(tasks, 'a', 1, now);
    expect(plan.toStop, ['a']);
    expect(statusOf(plan, 'a'), DownloadStatus.paused);
    expect(plan.toStart, ['b']);
    expect(statusOf(plan, 'c'), DownloadStatus.queued);
  });

  test('resume starts a paused task only when a slot is free', () {
    final paused = [task('a', DownloadStatus.paused, DateTime.utc(2026, 1, 1))];
    final started = scheduler.resume(paused, 'a', 2, now);
    expect(started.toStart, ['a']);

    final full = [
      task('live', DownloadStatus.downloading, DateTime.utc(2026, 1, 1)),
      task('a', DownloadStatus.paused, DateTime.utc(2026, 1, 2)),
    ];
    final waiting = scheduler.resume(full, 'a', 1, now);
    expect(waiting.toStart, isEmpty);
    expect(statusOf(waiting, 'a'), DownloadStatus.queued);
    expect(
      waiting.tasks.where((item) => item.status == DownloadStatus.downloading),
      hasLength(1),
    );
  });

  test('complete, fail, and cancel keep fifo and the concurrency cap', () {
    final tasks = [
      task('a', DownloadStatus.downloading, DateTime.utc(2026, 1, 1)),
      task('b', DownloadStatus.queued, DateTime.utc(2026, 1, 2)),
      task('c', DownloadStatus.queued, DateTime.utc(2026, 1, 3)),
    ];
    final done = scheduler.complete(tasks, 'a', 1, now);
    expect(statusOf(done, 'a'), DownloadStatus.completed);
    expect(done.toStart, ['b']);

    final failed = scheduler.fail(tasks, 'a', 'فایل پیدا نشد', 1, now);
    expect(statusOf(failed, 'a'), DownloadStatus.failed);
    expect(
      failed.tasks.firstWhere((item) => item.id == 'a').errorMessage,
      'فایل پیدا نشد',
    );
    expect(failed.tasks.firstWhere((item) => item.id == 'a').bytesReceived, 10);
    expect(failed.toStart, ['b']);

    final canceled = scheduler.cancel(tasks, 'a', 1, now);
    expect(canceled.tasks.map((item) => item.id), isNot(contains('a')));
    expect(canceled.toStop, ['a']);
    expect(canceled.toStart, ['b']);
    expect(
      canceled.tasks.where((item) => item.status == DownloadStatus.downloading),
      hasLength(1),
    );
  });

  test('retry keeps received bytes and waits when the queue is full', () {
    final tasks = [
      task('live', DownloadStatus.downloading, DateTime.utc(2026, 1, 1)),
      task('bad', DownloadStatus.failed, DateTime.utc(2026, 1, 2)),
    ];
    final plan = scheduler.retry(tasks, 'bad', 1, now);
    final retried = plan.tasks.firstWhere((item) => item.id == 'bad');
    expect(retried.status, DownloadStatus.queued);
    expect(retried.bytesReceived, 10);
    expect(retried.errorMessage, isNull);
    expect(plan.toStart, isEmpty);
  });

  test('fifo uses queue order before created time', () {
    final tasks = [
      task(
        'newer',
        DownloadStatus.queued,
        DateTime.utc(2026, 1, 3),
      ).copyWith(queueOrder: 0),
      task(
        'older',
        DownloadStatus.queued,
        DateTime.utc(2026, 1, 1),
      ).copyWith(queueOrder: 1),
    ];
    final plan = scheduler.fill(tasks, 1, now);
    expect(plan.toStart, ['newer']);
    expect(statusOf(plan, 'older'), DownloadStatus.queued);
  });

  test('drag reorders queued rows and leaves other rows fixed', () {
    final tasks = [
      task('done', DownloadStatus.completed, DateTime.utc(2026, 1, 2)),
      task(
        'q1',
        DownloadStatus.queued,
        DateTime.utc(2026, 1, 1),
      ).copyWith(queueOrder: 0),
      task(
        'q2',
        DownloadStatus.queued,
        DateTime.utc(2026, 1, 3),
      ).copyWith(queueOrder: 1),
      task('paused', DownloadStatus.paused, DateTime.utc(2026, 1, 4)),
    ];
    final visible = arrangeVisible(tasks);
    expect(visible.map((item) => item.id), ['paused', 'q1', 'done', 'q2']);
    final dragged = queuedOrderAfterDrag(
      visible: visible,
      oldIndex: 3,
      newIndex: 1,
    );
    expect(dragged, ['q2', 'q1']);
    final updated = reorderQueuedTasks(tasks, dragged!);
    expect(arrangeVisible(updated).map((item) => item.id), [
      'paused',
      'q2',
      'done',
      'q1',
    ]);
    expect(scheduler.fill(updated, 1, now).toStart, ['q2']);
    expect(
      queuedOrderAfterDrag(visible: visible, oldIndex: 0, newIndex: 2),
      isNull,
    );
  });

  test('reordering a filtered subset keeps hidden queued items', () {
    final tasks = [
      task(
        'hidden',
        DownloadStatus.queued,
        DateTime.utc(2026, 1, 1),
      ).copyWith(queueOrder: 0),
      task(
        'a',
        DownloadStatus.queued,
        DateTime.utc(2026, 1, 2),
      ).copyWith(queueOrder: 1),
      task(
        'b',
        DownloadStatus.queued,
        DateTime.utc(2026, 1, 3),
      ).copyWith(queueOrder: 2),
    ];
    final updated = reorderQueuedTasks(tasks, ['b', 'a']);
    final order =
        updated.where((item) => item.status == DownloadStatus.queued).toList()
          ..sort(compareQueue);
    expect(order.map((item) => item.id), ['hidden', 'b', 'a']);
  });

  test('a download keeps its start and records when it finishes', () {
    final started = DateTime.utc(2026, 11, 30, 10);
    final live = task(
      'a',
      DownloadStatus.downloading,
      DateTime.utc(2026, 1, 1),
    ).copyWith(startedAt: started);
    final done = scheduler.complete([live], 'a', 1, now);
    final finished = done.tasks.firstWhere((item) => item.id == 'a');
    expect(finished.completedAt, now);
    expect(finished.startedAt, started);
  });

  test('starting a queued download stamps the start', () {
    final queued = [task('a', DownloadStatus.queued, DateTime.utc(2026, 1, 1))];
    final plan = scheduler.fill(queued, 1, now);
    expect(plan.tasks.single.startedAt, now);
  });

  test('retrying a failure starts the clock over', () {
    final failed = task(
      'a',
      DownloadStatus.failed,
      DateTime.utc(2026, 1, 1),
    ).copyWith(startedAt: DateTime.utc(2026, 1, 1));
    final plan = scheduler.retry([failed], 'a', 1, now);
    expect(plan.tasks.single.startedAt, now);
  });

  test('resuming a pause keeps the original start', () {
    final started = DateTime.utc(2026, 11, 30, 9);
    final paused = task(
      'a',
      DownloadStatus.paused,
      DateTime.utc(2026, 1, 1),
    ).copyWith(startedAt: started);
    final plan = scheduler.resume([paused], 'a', 1, now);
    expect(plan.tasks.single.startedAt, started);
  });
}

DownloadStatus statusOf(QueuePlan plan, String id) {
  return plan.tasks.firstWhere((task) => task.id == id).status;
}
