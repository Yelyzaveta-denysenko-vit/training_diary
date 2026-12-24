import 'dart:async';

import 'package:training_diary/async/events.dart';

Stream<int> withMiddleError() async* {
  yield 1;
  yield 2;
  throw StateError('збій посередині');
}

Future<void> main() async {
  // п. 11: помилка посередині потоку — await for і listen(cancelOnError: false).
  try {
    await for (final n in withMiddleError()) {
      print('await for отримав $n');
    }
  } on StateError catch (e) {
    print('await for зупинився з помилкою: ${e.message}');
  }
  final controller = StreamController<int>();
  final got = <String>[];
  final done = Completer<void>();
  final sub = controller.stream.listen(
    (n) => got.add('$n'),
    onError: (Object e) => got.add('помилка'),
    onDone: done.complete,
    cancelOnError: false,
  );
  controller
    ..add(1)
    ..addError(StateError('збій'))
    ..add(3);
  await controller.close();
  await done.future;
  await sub.cancel();
  print('listen(cancelOnError: false) отримав: $got');

  // п. 12: одноразова підписка проти широкомовного потоку.
  final single = DiaryEvents();
  final s1 = single.stream.listen((_) {});
  try {
    single.stream.listen((_) {});
  } on StateError catch (e) {
    print('Друга підписка на одноразовий потік: ${e.message}');
  }
  await s1.cancel();
  final broadcast = StreamController<String>.broadcast();
  final a = <String>[], b = <String>[];
  final sa = broadcast.stream.listen(a.add);
  final sb = broadcast.stream.listen(b.add);
  broadcast.add('created');
  await Future<void>.delayed(Duration.zero);
  print('Широкомовний: перший отримав $a, другий отримав $b');
  await sa.cancel();
  await sb.cancel();
  await broadcast.close();

  // п. 13: конвеєр трансформації потоку подій.
  final events = DiaryEvents();
  final pipeline = events.stream
      .where((e) => e.kind != 'deleted')
      .map((e) => '${e.kind.toUpperCase()} ${e.trainingId}')
      .take(2)
      .toList();
  events
    ..add('created', 't1')
    ..add('deleted', 't0')
    ..add('updated', 't1')
    ..add('created', 't2');
  print('Конвеєр where → map → take(2): ${await pipeline}');
  await events.close();
}
