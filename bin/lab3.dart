import 'dart:async';

import 'package:training_diary/async/async_repository.dart';
import 'package:training_diary/async/timing.dart';
import 'package:training_diary/model/training.dart';
import 'package:training_diary/workout.dart' show rawWorkouts;

Future<void> main() async {
  final sequential = await runSequential();
  final concurrent = await runConcurrent();
  print('Послідовно: ${sequential.inMilliseconds} мс');
  print('Одночасно (Future.wait): ${concurrent.inMilliseconds} мс');

  final repo = AsyncRepository<Training>((t) => '${t.isoDate}-${t.activity}');
  final first = Training.fromCsv(rawWorkouts.first);

  // Правильно: чекаємо збереження.
  final id = await repo.save(first);
  print(
    'Після await save: у сховищі ${repo.length}, load -> ${await repo.load(id)}',
  );

  // «Забутий await»: виклик без await, результат ще не записаний.
  final second = Training.fromCsv(rawWorkouts[1]);
  unawaited(repo.save(second)); // навмисно без await — демонстрація п. 3
  print('Одразу після save без await: у сховищі ${repo.length}');
  await Future<void>.delayed(storageDelay * 2);
  print(
    'Через ${storageDelay.inMilliseconds * 2} мс: у сховищі ${repo.length}',
  );

  try {
    await repo.delete('немає-такого');
  } on StateError catch (e) {
    print('Помилка видалення: ${e.message}');
  }
}
