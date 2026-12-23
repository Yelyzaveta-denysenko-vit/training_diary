import 'dart:async';
import 'dart:isolate';

/// Операція, що завершується помилкою, якщо [fail] = true (ЛР 3, п. 5).
Future<int> maybeFail(int n, {bool fail = false}) async {
  await Future<void>.delayed(const Duration(milliseconds: 100));
  if (fail) throw StateError('операція $n не вдалася');
  return n;
}

/// Важке синхронне обчислення: кількість простих чисел до [limit] (п. 14).
int countPrimes(int limit) {
  var count = 0;
  for (var n = 2; n <= limit; n++) {
    var prime = true;
    for (var d = 2; d * d <= n; d++) {
      if (n % d == 0) {
        prime = false;
        break;
      }
    }
    if (prime) count++;
  }
  return count;
}

/// Глобальний лічильник для експерименту з ізолятом (п. 15).
var globalCounter = 0;

/// Змінює глобальну змінну всередині [Isolate.run] і повертає її значення там.
Future<int> bumpInIsolate() => Isolate.run(() {
  globalCounter += 100;
  return globalCounter;
});
