import 'dart:io';

import 'package:args/args.dart';
import 'package:http/http.dart' as http;
import 'package:training_diary/training_diary.dart';

Future<void> main(List<String> arguments) async {
  final parser = buildParser();
  final ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (e) {
    stderr.writeln(e.message);
    stderr.writeln(usage(parser));
    exitCode = 64;
    return;
  }
  if (args.flag('help') || args.command == null) {
    print(usage(parser));
    return;
  }
  if (args.command?.name == 'weather') {
    final client = http.Client();
    try {
      final w = await fetchWeather(client);
      print('Зараз у Харкові: $w');
      print(w.goodForRun ? 'Можна бігти надворі' : 'Краще тренування в залі');
    } on WeatherException catch (e) {
      stderr.writeln('Погоду отримати не вдалося: $e');
      exitCode = 69;
    } finally {
      client.close();
    }
    return;
  }
  if (args.command?.name == 'stats') {
    final rest = args.command?.rest ?? const [];
    if (rest.isEmpty) {
      stderr.writeln('Не вказано CSV-файл');
      exitCode = 64;
      return;
    }
    try {
      final s = await readCsvStats(rest.first);
      print('Тренувань: ${s.valid}, пропущено рядків: ${s.skipped}');
      print('Разом: ${s.minutes} хв, ${s.km.toStringAsFixed(1)} км');
    } on FileSystemException catch (e) {
      stderr.writeln('Файл не прочитано: ${e.message} (${e.path})');
      exitCode = 66;
    }
    return;
  }
  final path = diaryPath(
    Directory.current.path,
    fileName: args.option('file') ?? defaultFileName,
  );
  final command = args.command;
  try {
    final items = await loadTrainings(path);
    switch (command?.name) {
      case 'list':
        final activity = command?.option('activity');
        final limit = int.tryParse(command?.option('limit') ?? '') ?? 10;
        final shown = items
            .where((t) => activity == null || t.activity == activity)
            .take(limit);
        shown.forEach(print);
        print('Показано ${shown.length} з ${items.length}');
      case 'add':
        final rest = command?.rest ?? const [];
        if (rest.isEmpty) {
          stderr.writeln('Не вказано рядок тренування');
          exitCode = 64;
          return;
        }
        final t = Training.fromCsv(rest.first);
        await saveTrainings(path, [...items, t]);
        print('Додано: $t');
    }
  } on FormatException catch (e) {
    stderr.writeln('Помилка даних: ${e.message}');
    exitCode = 65;
  } on TrainingFormatException catch (e) {
    stderr.writeln(e);
    exitCode = 65;
  }
}
