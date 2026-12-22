import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:training_diary/training_diary.dart';

void main() {
  late Directory tmp;

  setUp(() async => tmp = await Directory.systemTemp.createTemp('diary'));
  tearDown(() async => tmp.delete(recursive: true));

  group('сховище JSON', () {
    test('збережене читається назад без змін', () async {
      final path = diaryPath(tmp.path);
      final items = [Training.fromCsv('2026-11-02;біг;35;6.2;152;4')];
      await saveTrainings(path, items);
      expect(await loadTrainings(path), equals(items));
    });

    test('неіснуючий файл дає порожній список', () async {
      expect(await loadTrainings(p.join(tmp.path, 'none.json')), isEmpty);
    });

    test('не масив у файлі дає FormatException', () async {
      final path = diaryPath(tmp.path);
      await File(path).writeAsString('{"a": 1}');
      expect(loadTrainings(path), throwsFormatException);
    });
  });

  group('аргументи', () {
    final parser = buildParser();

    test('list з фільтром і лімітом', () {
      final r = parser.parse(['list', '-a', 'біг', '-n', '3']);
      expect(r.command?.name, 'list');
      expect(r.command?.option('activity'), 'біг');
      expect(r.command?.option('limit'), '3');
    });

    test('невідома опція дає FormatException', () {
      expect(() => parser.parse(['--nope']), throwsFormatException);
    });
  });
}
