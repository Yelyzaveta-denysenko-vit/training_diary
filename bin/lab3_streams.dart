import 'dart:async';

import 'package:training_diary/async/async_repository.dart';
import 'package:training_diary/async/events.dart';
import 'package:training_diary/model/training.dart';
import 'package:training_diary/workout.dart' show rawWorkouts;

Future<void> main() async {
  final repo = AsyncRepository<Training>((t) => '${t.isoDate}-${t.activity}');
  for (final line in rawWorkouts.take(3)) {
    await repo.save(Training.fromCsv(line));
  }

  // п. 8: лінивість генератора — onStart не викликається, поки немає підписки.
  final stream = repo.watchAll(onStart: () => print('  [генератор стартував]'));
  print('Потік створено, підписки ще немає');
  await Future<void>.delayed(const Duration(milliseconds: 300));
  print('Через 300 мс — підписуюсь через await for:');
  // п. 7: споживання через await for.
  await for (final t in stream) {
    print('  отримано: ${t.isoDate} ${t.activity}');
  }

  // п. 9: три події до підписки не губляться.
  final events = DiaryEvents();
  events
    ..add('created', 'a')
    ..add('updated', 'a')
    ..add('deleted', 'b');
  print('Три події додано до підписки');
  // п. 10: listen зі збереженням підписки і явним скасуванням.
  final received = <String>[];
  final StreamSubscription<DiaryEvent> sub = events.stream.listen(
    (e) => received.add('${e.kind}:${e.trainingId}'),
  );
  await Future<void>.delayed(Duration.zero);
  print('Отримано після підписки: $received');
  await sub.cancel();
  await events.close();
}
