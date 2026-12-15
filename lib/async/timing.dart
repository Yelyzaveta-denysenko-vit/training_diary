/// Заміри послідовного й одночасного очікування (ЛР 3, п. 4).
library;

/// Імітована затримка однієї операції.
const operationDelay = Duration(milliseconds: 500);

/// Кількість операцій у замірі.
const operationCount = 3;

/// Одна «повільна» операція: чекає [operationDelay] і повертає свій номер.
Future<int> slowOperation(int n) async {
  await Future<void>.delayed(operationDelay);
  return n;
}

/// Виконує [operationCount] операцій одна за одною; повертає витрачений час.
Future<Duration> runSequential() async {
  final watch = Stopwatch()..start();
  for (var i = 0; i < operationCount; i++) {
    await slowOperation(i);
  }
  return watch.elapsed;
}

/// Запускає ті самі операції одночасно через [Future.wait].
Future<Duration> runConcurrent() async {
  final watch = Stopwatch()..start();
  await Future.wait([
    for (var i = 0; i < operationCount; i++) slowOperation(i),
  ]);
  return watch.elapsed;
}
