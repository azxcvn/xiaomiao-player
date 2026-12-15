import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:moumou/services/background_task_queue.dart';
import 'package:path/path.dart' as p;

/// 测试用 isolate 入口：支持 echo / log 两种操作。
void _testWorker(BackgroundTaskRequest request) {
  if (request.operation == 'echo') {
    request.replyPort.send([0, request.argument]);
    return;
  }
  if (request.operation == 'log') {
    final args = request.argument! as Map;
    final path = args['path'] as String;
    final label = args['label'] as String;
    final delayMs = args['delayMs'] as int;
    final file = File(path);
    file.writeAsStringSync(
      '$label-start\n',
      mode: FileMode.append,
      flush: true,
    );
    final sw = Stopwatch()..start();
    while (sw.elapsedMilliseconds < delayMs) {}
    file.writeAsStringSync('$label-end\n', mode: FileMode.append, flush: true);
    request.replyPort.send([0, label]);
    return;
  }
  request.replyPort.send([1, '未知操作：${request.operation}']);
}

/// 轮询等待日志文件出现指定文本。
Future<void> _waitForLog(
  String path,
  String text, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final sw = Stopwatch()..start();
  while (sw.elapsed < timeout) {
    if (File(path).existsSync() &&
        File(path).readAsStringSync().contains(text)) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  throw TimeoutException('等待日志超时：$text');
}

/// 单通道后台任务队列测试：
/// - 任务严格串行执行；
/// - 取消排队任务立即生效；
/// - 取消正在执行的任务会停掉 isolate，队列继续；
/// - 高优先级任务抢占低优先级任务，被抢占任务重新排队。
void main() {
  test('任务串行执行', () async {
    final tmp = Directory.systemTemp.createTempSync('moumou_queue_');
    addTearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });
    final logPath = p.join(tmp.path, 'log.txt');
    final queue = BackgroundTaskQueue(workerMain: _testWorker);

    final first = queue.schedule<String>(
      operation: 'log',
      argument: {'path': logPath, 'label': 'a', 'delayMs': 60},
    );
    final second = queue.schedule<String>(
      operation: 'log',
      argument: {'path': logPath, 'label': 'b', 'delayMs': 60},
    );

    expect(await first.future, 'a');
    expect(await second.future, 'b');
    expect(File(logPath).readAsLinesSync(), [
      'a-start',
      'a-end',
      'b-start',
      'b-end',
    ]);
  });

  test('取消排队任务不影响正在执行的任务', () async {
    final tmp = Directory.systemTemp.createTempSync('moumou_queue_');
    addTearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });
    final logPath = p.join(tmp.path, 'log.txt');
    final queue = BackgroundTaskQueue(workerMain: _testWorker);

    final running = queue.schedule<String>(
      operation: 'log',
      argument: {'path': logPath, 'label': 'a', 'delayMs': 120},
    );
    final queued = queue.schedule<String>(
      operation: 'echo',
      argument: 'queued',
    );
    queued.cancel();

    await expectLater(queued.future, throwsA(isA<BackgroundTaskCancelled>()));
    expect(await running.future, 'a');

    final next = queue.schedule<String>(operation: 'echo', argument: 'next');
    expect(await next.future, 'next');
  });

  test('取消正在执行的任务会终止 isolate，队列继续', () async {
    final tmp = Directory.systemTemp.createTempSync('moumou_queue_');
    addTearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });
    final logPath = p.join(tmp.path, 'log.txt');
    final queue = BackgroundTaskQueue(workerMain: _testWorker);

    final slow = queue.schedule<String>(
      operation: 'log',
      argument: {'path': logPath, 'label': 'slow', 'delayMs': 3000},
    );
    await _waitForLog(logPath, 'slow-start');
    slow.cancel();

    await expectLater(slow.future, throwsA(isA<BackgroundTaskCancelled>()));
    final next = queue.schedule<String>(operation: 'echo', argument: 'next');
    expect(
      await next.future.timeout(const Duration(seconds: 2)),
      'next',
    );
    expect(File(logPath).readAsStringSync().contains('slow-end'), isFalse);
  });

  test('高优先级任务抢占低优先级任务并重新排队', () async {
    final tmp = Directory.systemTemp.createTempSync('moumou_queue_');
    addTearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });
    final logPath = p.join(tmp.path, 'log.txt');
    final queue = BackgroundTaskQueue(workerMain: _testWorker);

    final low = queue.schedule<String>(
      operation: 'log',
      argument: {'path': logPath, 'label': 'low', 'delayMs': 2000},
    );
    await _waitForLog(logPath, 'low-start');
    final high = queue.schedule<String>(
      operation: 'echo',
      argument: 'high',
      priority: 10,
    );

    expect(
      await high.future.timeout(const Duration(seconds: 1)),
      'high',
    );
    expect(File(logPath).readAsStringSync().contains('low-end'), isFalse);

    low.cancel();
    await expectLater(low.future, throwsA(isA<BackgroundTaskCancelled>()));
  });
}
