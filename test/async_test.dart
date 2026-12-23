import 'package:test/test.dart';
import 'package:training_diary/async/async_repository.dart';
import 'package:training_diary/async/errors_isolate.dart';
import 'package:training_diary/async/events.dart';

void main() {
  group('AsyncRepository', () {
    late AsyncRepository<String> repo;

    setUp(() => repo = AsyncRepository<String>((s) => s));

    test('save, потім load повертає той самий елемент', () async {
      final id = await repo.save('біг');
      expect(await repo.load(id), 'біг');
    });

    test('load невідомого id повертає null', () async {
      expect(await repo.load('немає'), isNull);
    });

    test('delete невідомого id завершується StateError', () async {
      await expectLater(repo.delete('немає'), throwsStateError);
    });

    test('delete прибирає елемент', () async {
      await repo.save('йога');
      await repo.delete('йога');
      expect(repo.length, 0);
    });

    test('watchAll видає елементи в порядку збереження', () async {
      for (final s in ['a', 'b', 'c']) {
        await repo.save(s);
      }
      await expectLater(
        repo.watchAll(interval: Duration.zero),
        emitsInOrder(['a', 'b', 'c', emitsDone]),
      );
    });
  });

  group('DiaryEvents', () {
    test('події до підписки не губляться, порядок зберігається', () async {
      final events = DiaryEvents()
        ..add('created', '1')
        ..add('updated', '1');
      final kinds = events.stream.map((e) => e.kind);
      final done = expectLater(
        kinds,
        emitsInOrder(['created', 'updated', emitsDone]),
      );
      await events.close();
      await done;
    });

    test('помилка в потоці доходить до слухача', () async {
      final events = DiaryEvents()..addError(StateError('збій'));
      final done = expectLater(events.stream, emitsError(isStateError));
      await events.close();
      await done;
    });
  });

  group('ізолят', () {
    test('countPrimes рахує правильно', () {
      expect(countPrimes(30), 10);
    });

    test('зміна глобальної змінної в ізоляті не видна в головному', () async {
      expect(await bumpInIsolate(), 100);
      expect(globalCounter, 0);
    });
  });
}
