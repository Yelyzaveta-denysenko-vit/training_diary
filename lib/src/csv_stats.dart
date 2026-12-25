import 'dart:convert';
import 'dart:io';

import '../model/training.dart';

/// Підсумок потокового читання CSV-файлу.
typedef CsvStats = ({int valid, int skipped, int minutes, double km});

/// Читає CSV-файл [path] рядок за рядком і рахує підсумок (ЛР 4, п. 8).
///
/// Файл не завантажується в пам'ять цілком: `openRead` віддає його частинами,
/// декодери перетворюють байти на рядки. Порожні рядки ігноруються,
/// пошкоджені потрапляють у `skipped`.
Future<CsvStats> readCsvStats(String path) async {
  final lines = File(path)
      .openRead()
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  var valid = 0, skipped = 0, minutes = 0;
  var km = 0.0;
  await for (final line in lines) {
    if (line.trim().isEmpty) continue;
    final t = Training.tryParse(line);
    if (t == null) {
      skipped++;
      continue;
    }
    valid++;
    minutes += t.durationMin;
    km += t.distanceKm;
  }
  return (valid: valid, skipped: skipped, minutes: minutes, km: km);
}
