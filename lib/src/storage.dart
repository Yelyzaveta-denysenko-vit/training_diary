import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../model/training.dart';
import 'training_json.dart';

/// Ім'я файлу щоденника за замовчуванням.
const defaultFileName = 'diary.json';

/// Повертає шлях до файлу щоденника в теці [dir].
String diaryPath(String dir, {String fileName = defaultFileName}) =>
    p.join(dir, fileName);

/// Зберігає [items] у файл [path] у форматі JSON.
Future<void> saveTrainings(String path, Iterable<Training> items) async {
  final text = const JsonEncoder.withIndent('  ')
      .convert(items.map((t) => t.toJson()).toList());
  await File(path).writeAsString(text);
}

/// Завантажує тренування з файлу [path]; якщо файлу немає — порожній список.
///
/// Кидає [FormatException], якщо вміст не є списком тренувань.
Future<List<Training>> loadTrainings(String path) async {
  final file = File(path);
  if (!await file.exists()) return [];
  final decoded = jsonDecode(await file.readAsString());
  if (decoded is! List) {
    throw const FormatException('очікувався JSON-масив тренувань');
  }
  return [
    for (final item in decoded)
      if (item is Map<String, Object?>)
        trainingFromJson(item)
      else
        throw const FormatException('елемент масиву не є об\'єктом'),
  ];
}
