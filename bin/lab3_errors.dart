import 'dart:async';
import 'dart:isolate';

import 'package:training_diary/async/errors_isolate.dart';

Future<void> main() async {
  // п. 5: Future.wait — перша помилка, інші результати губляться.
  try {
    await Future.wait([maybeFail(1), maybeFail(2, fail: true), maybeFail(3)]);
  } on StateError catch (e) {
    print('Future.wait: $e');
  }
  // .wait на записі — ParallelWaitError з усіма значеннями і помилками.
  try {
    await (maybeFail(1), maybeFail(2, fail: true), maybeFail(3)).wait;
  } on ParallelWaitError<
    (int?, int?, int?),
    (AsyncError?, AsyncError?, AsyncError?)
  > catch (e) {
    print('.wait values: ${e.values}');
    print('.wait errors: ${e.errors.$2?.error}');
  }

  // п. 6: try/catch навколо виклику без await не ловить помилку.
  await runZonedGuarded(() async {
    try {
      unawaited(maybeFail(9, fail: true)); // без await — свідомо
      print('try завершився без винятку');
    } on StateError {
      print('сюди не доходить');
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }, (error, _) => print('Неспіймана асинхронна помилка: $error'));

  // п. 14: важке обчислення в головному ізоляті і в Isolate.run.
  const limit = 3000000;
  var sw = Stopwatch()..start();
  final a = countPrimes(limit);
  print('У головному ізоляті: $a простих за ${sw.elapsedMilliseconds} мс');
  sw = Stopwatch()..start();
  final b = await Isolate.run(() => countPrimes(limit));
  print('В Isolate.run: $b простих за ${sw.elapsedMilliseconds} мс');
  // Одночасно два обчислення: у головному і в ізоляті.
  sw = Stopwatch()..start();
  await Future.wait([
    Isolate.run(() => countPrimes(limit)),
    Isolate.run(() => countPrimes(limit)),
  ]);
  print(
    'Два обчислення в двох ізолятах одночасно: ${sw.elapsedMilliseconds} мс',
  );

  // п. 15: зміна глобальної змінної в ізоляті.
  final inside = await bumpInIsolate();
  print('globalCounter в ізоляті: $inside, у головному: $globalCounter');
}
