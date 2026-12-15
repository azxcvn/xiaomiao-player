/// 单通道可取消后台任务队列：同一时间只运行一个 isolate 任务。
///
/// 任务按优先级排队（高优先级先跑）；高优先级任务到达时会抢占正在跑的
/// 低优先级任务，被抢占的任务重新排回队列。取消排队任务会立即生效；
/// 取消正在跑的任务则直接终止 isolate。
library;

import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show VoidCallback;

/// 后台任务被取消时抛出的异常。
class BackgroundTaskCancelled implements Exception {
  const BackgroundTaskCancelled();

  @override
  String toString() => 'BackgroundTaskCancelled';
}

/// 可取消后台任务句柄。
class BackgroundTaskHandle<T> {
  final Future<T> future;
  final VoidCallback cancel;

  const BackgroundTaskHandle({required this.future, required this.cancel});
}

/// 传给 isolate 入口的任务请求。
class BackgroundTaskRequest {
  final SendPort replyPort;
  final String operation;
  final Object? argument;

  const BackgroundTaskRequest({
    required this.replyPort,
    required this.operation,
    required this.argument,
  });
}

/// 单通道后台任务队列。
class BackgroundTaskQueue {
  BackgroundTaskQueue({required this.workerMain});

  final void Function(BackgroundTaskRequest request) workerMain;

  final List<_QueuedTask> _pending = [];
  _QueuedTask? _active;
  bool _starting = false;
  int _nextSequence = 0;

  /// 提交一个后台任务。优先级越大越先执行。
  BackgroundTaskHandle<T> schedule<T>({
    required String operation,
    required Object? argument,
    int priority = 0,
  }) {
    final task = _QueuedTask(
      sequence: _nextSequence++,
      priority: priority,
      operation: operation,
      argument: argument,
    );
    _pending.add(task);
    _pending.sort(_compareTasks);
    _preemptIfNeeded();
    _pump();
    return BackgroundTaskHandle<T>(
      future: task.completer.future.then((value) => value as T),
      cancel: () => _cancel(task),
    );
  }

  static int _compareTasks(_QueuedTask a, _QueuedTask b) {
    final byPriority = b.priority.compareTo(a.priority);
    if (byPriority != 0) return byPriority;
    return a.sequence.compareTo(b.sequence);
  }

  /// 高优先级任务到达时，把正在跑的低优先级任务放回队列。
  void _preemptIfNeeded() {
    final active = _active;
    if (active == null || active.done || active.canceled) return;
    if (_pending.isEmpty || _pending.first.priority <= active.priority) return;
    active
      ..active = false
      ..preempted = true;
    _active = null;
    _pending.add(active);
    _pending.sort(_compareTasks);
    final isolate = active.isolate;
    active.isolate = null;
    active.port?.close();
    active.port = null;
    if (isolate != null) {
      isolate.kill(priority: Isolate.immediate);
    }
    _pump();
  }

  void _pump() {
    if (_starting || _active != null) return;
    while (_pending.isNotEmpty) {
      final task = _pending.removeAt(0);
      if (task.done || task.canceled) continue;
      task
        ..preempted = false
        ..active = true;
      _active = task;
      _start(task);
      return;
    }
  }

  Future<void> _start(_QueuedTask task) async {
    _starting = true;
    final port = ReceivePort();
    task.port = port;
    port.listen((message) => _onMessage(task, message));
    Isolate isolate;
    try {
      isolate = await Isolate.spawn<BackgroundTaskRequest>(
        workerMain,
        BackgroundTaskRequest(
          replyPort: port.sendPort,
          operation: task.operation,
          argument: task.argument,
        ),
      );
    } catch (e, st) {
      _starting = false;
      task.port?.close();
      task.port = null;
      if (!task.done) {
        _finishError(task, e, st);
      } else {
        if (_active == task) _active = null;
        _pump();
      }
      return;
    }
    _starting = false;
    if (task.done || task.canceled || task.preempted) {
      isolate.kill(priority: Isolate.immediate);
      task.port?.close();
      task.port = null;
      if (_active == task) _active = null;
      _pump();
      return;
    }
    task.isolate = isolate;
  }

  void _onMessage(_QueuedTask task, Object? message) {
    if (task.done || task.canceled || task.preempted || _active != task) {
      return;
    }
    try {
      final reply = message as List;
      if (reply.isEmpty) {
        throw const FormatException('后台任务返回为空');
      }
      if (reply[0] == 0) {
        _finishValue(task, reply.length > 1 ? reply[1] : null);
      } else {
        _finishError(
          task,
          Exception(reply.length > 1 ? '${reply[1]}' : '后台任务失败'),
        );
      }
    } catch (e, st) {
      _finishError(task, e, st);
    }
  }

  void _finishValue(_QueuedTask task, Object? value) {
    if (task.done) return;
    task
      ..done = true
      ..active = false
      ..isolate = null;
    task.port?.close();
    task.port = null;
    task.completer.complete(value);
    if (_active == task) {
      _active = null;
      _pump();
    }
  }

  void _finishError(_QueuedTask task, Object error, [StackTrace? stackTrace]) {
    if (task.done) return;
    task
      ..done = true
      ..active = false;
    task.port?.close();
    task.port = null;
    final isolate = task.isolate;
    task.isolate = null;
    if (isolate != null) {
      isolate.kill(priority: Isolate.immediate);
    }
    task.completer.completeError(error, stackTrace);
    if (_active == task) {
      _active = null;
      _pump();
    }
  }

  void _cancel(_QueuedTask task) {
    if (task.done) return;
    task
      ..canceled = true
      ..done = true;
    if (task.active) {
      task.active = false;
      final isolate = task.isolate;
      task.isolate = null;
      task.port?.close();
      task.port = null;
      if (isolate != null) {
        isolate.kill(priority: Isolate.immediate);
      }
      task.completer.completeError(const BackgroundTaskCancelled());
      if (_active == task) {
        _active = null;
        _pump();
      }
      return;
    }
    _pending.remove(task);
    task.completer.completeError(const BackgroundTaskCancelled());
  }
}

class _QueuedTask {
  _QueuedTask({
    required this.sequence,
    required this.priority,
    required this.operation,
    required this.argument,
  });

  final int sequence;
  final int priority;
  final String operation;
  final Object? argument;
  final Completer<Object?> completer = Completer<Object?>();
  Isolate? isolate;
  ReceivePort? port;
  bool done = false;
  bool canceled = false;
  bool preempted = false;
  bool active = false;
}
