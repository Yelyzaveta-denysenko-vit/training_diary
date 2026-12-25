import 'package:args/args.dart';

/// Розбирач аргументів командного рядка щоденника (ЛР 4, п. 6).
///
/// Команди: `list` (показати тренування), `add` (додати рядок CSV),
/// `weather` (погода для пробіжки), `stats` (підсумок великого CSV-файлу).
/// Опції: `--file`, `--activity`, `--limit`, а також `--help`.
ArgParser buildParser() {
  final parser = ArgParser()
    ..addOption(
      'file',
      abbr: 'f',
      help: 'Файл щоденника',
      defaultsTo: 'diary.json',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Показати довідку');
  parser.addCommand('list')
    ..addOption('activity', abbr: 'a', help: 'Лише цей вид активності')
    ..addOption(
      'limit',
      abbr: 'n',
      help: 'Скільки записів показати',
      defaultsTo: '10',
    );
  parser.addCommand('add');
  parser.addCommand('weather');
  parser.addCommand('stats');
  return parser;
}

/// Текст довідки.
String usage(ArgParser parser) =>
    'Використання: diary [--file шлях] <list|add|weather|stats> [опції]\n'
    '  list [--activity вид] [--limit N]  показати тренування\n'
    '  add "дата;вид;хв;км;пульс;самопочуття"  додати тренування\n'
    '  weather  чи можна бігти надворі (погода в Харкові)\n'
    '  stats файл.csv  підсумок CSV-файлу без завантаження в пам\'ять\n\n'
    '${parser.usage}';
