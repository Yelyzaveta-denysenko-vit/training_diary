import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:training_diary/training_diary.dart';

void main() {
  late Directory tmp;

  setUp(() async => tmp = await Directory.systemTemp.createTemp('csv'));
  tearDown(() async => tmp.delete(recursive: true));

  test('рахує коректні рядки, пропускає пошкоджені й порожні', () async {
    final path = p.join(tmp.path, 'a.csv');
    await File(path).writeAsString(
      '2026-11-02;біг;35;6.2;152;4\n\nпогано\n2026-11-07;йога;60;0;96;5',
    );
    final s = await readCsvStats(path);
    expect(s.valid, 2);
    expect(s.skipped, 1);
    expect(s.minutes, 95);
    expect(s.km, closeTo(6.2, 1e-9));
  });

  test('неіснуючий файл дає FileSystemException', () {
    expect(
      readCsvStats(p.join(tmp.path, 'none.csv')),
      throwsA(isA<FileSystemException>()),
    );
  });
}
