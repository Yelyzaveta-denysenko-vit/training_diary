/// Розбір, перевірка й агрегація записів щоденника тренувань (ЛР 1, варіант 7).
///
/// Класи в ЛР 1 навмисно не використовуються: тренування — це запис (record),
/// обробка — функції над колекціями.
library;

/// Тренування: дата, вид активності, тривалість, дистанція, пульс, самопочуття.
typedef Workout = ({
  DateTime date,
  String activity,
  int durationMin,
  double distanceKm,
  int pulse,
  int wellbeing,
});

/// Результат розбору рядка: тренування або опис помилки (рівно одне з полів не `null`).
typedef ParseResult = ({Workout? workout, String? error});

/// Роздільник полів у вхідних рядках.
const fieldSeparator = ';';

/// Кількість полів у коректному рядку.
const fieldCount = 6;

/// Мінімальна допустима тривалість тренування, хв.
const minDurationMin = 1;

/// Максимальна допустима тривалість тренування, хв (доба).
const maxDurationMin = 24 * 60;

/// Максимальна правдоподібна дистанція одного тренування, км.
const maxDistanceKm = 300.0;

/// Мінімальний правдоподібний пульс, уд./хв.
const minPulse = 30;

/// Максимальний правдоподібний пульс, уд./хв.
const maxPulse = 230;

/// Найнижча оцінка самопочуття.
const minWellbeing = 1;

/// Найвища оцінка самопочуття.
const maxWellbeing = 5;

/// Вхідні дані: `дата;вид;тривалість хв;дистанція км;пульс;самопочуття 1–5`.
///
/// Рядки 16–18 навмисно пошкоджені: відсутнє поле, нечислове значення,
/// некоректна дата; рядки 19–20 розбираються, але не проходять валідацію.
const rawWorkouts = [
  '2026-11-02;біг;35;6.2;152;4',
  '2026-11-03;плавання;45;1.5;128;5',
  '2026-11-04;велосипед;80;28.4;138;4',
  '2026-11-06;біг;40;7.1;158;3',
  '2026-11-07;йога;60;0;96;5',
  '2026-11-09;біг;55;10.0;162;4',
  '2026-11-10;велосипед;95;34.0;141;3',
  '2026-11-12;плавання;50;1.8;131;4',
  '2026-11-13;біг;30;5.0;149;5',
  '2026-11-15;ходьба;70;6.5;104;5',
  '2026-11-17;велосипед;120;45.3;136;2',
  '2026-11-18;біг;45;8.3;160;4',
  '2026-11-20;йога;45;0;92;5',
  '2026-11-22;ходьба;90;8.0;108;4',
  '2026-11-24;плавання;40;1.4;126;3',
  '2026-11-25;біг;38;6.8;155',
  '2026-11-26;велосипед;довго;30.1;140;4',
  '2026-02-30;біг;33;5.5;150;4',
  '2026-11-28;біг;35;6.0;251;4',
  '2026-11-29;ходьба;0;3.1;100;9',
];

/// Розбирає рядок [line] у тренування.
///
/// Не кидає винятків: пошкоджений рядок повертає запис з описом помилки.
ParseResult parseLine(String line) {
  final fields = line.split(fieldSeparator).map((f) => f.trim()).toList();
  if (fields.length != fieldCount) {
    return (
      workout: null,
      error: 'очікувалося $fieldCount полів, отримано ${fields.length}',
    );
  }
  final date = parseStrictDate(fields[0]);
  final duration = int.tryParse(fields[2]);
  final distance = double.tryParse(fields[3]);
  final pulse = int.tryParse(fields[4]);
  final wellbeing = int.tryParse(fields[5]);
  if (date == null) {
    return (workout: null, error: 'некоректна дата «${fields[0]}»');
  }
  if (duration == null ||
      distance == null ||
      pulse == null ||
      wellbeing == null) {
    return (workout: null, error: 'нечислове значення в числовому полі');
  }
  return (
    workout: (
      date: date,
      activity: fields[1],
      durationMin: duration,
      distanceKm: distance,
      pulse: pulse,
      wellbeing: wellbeing,
    ),
    error: null,
  );
}

/// Розбирає дату `РРРР-ММ-ДД` і відкидає неіснуючі дати.
///
/// `DateTime.tryParse('2026-02-30')` не повертає `null`, а переносить дату на
/// 2 березня, тому після розбору перевіряємо, що день і місяць не змінилися.
DateTime? parseStrictDate(String text) {
  final parsed = DateTime.tryParse(text);
  if (parsed == null) return null;
  final parts = text.split('-');
  if (parts.length != 3) return null;
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (parsed.month != month || parsed.day != day) return null;
  return parsed;
}

/// Перевіряє діапазони значень тренування [w]; повертає перелік порушень.
List<String> validate(Workout w) => [
  if (w.durationMin < minDurationMin || w.durationMin > maxDurationMin)
    'тривалість ${w.durationMin} хв поза межами $minDurationMin–$maxDurationMin',
  if (w.distanceKm < 0 || w.distanceKm > maxDistanceKm)
    'дистанція ${w.distanceKm} км поза межами 0–$maxDistanceKm',
  if (w.pulse < minPulse || w.pulse > maxPulse)
    'пульс ${w.pulse} поза межами $minPulse–$maxPulse',
  if (w.wellbeing < minWellbeing || w.wellbeing > maxWellbeing)
    'самопочуття ${w.wellbeing} поза шкалою $minWellbeing–$maxWellbeing',
  if (w.activity.isEmpty) 'не вказано вид активності',
];

/// Залишає лише тренування з активністю [activity].
Iterable<Workout> byActivity(Iterable<Workout> items, String activity) =>
    items.where((w) => w.activity == activity);

/// Перетворює тренування з дистанцією на середній темп, хв/км.
Iterable<double> paces(Iterable<Workout> items) => items
    .where((w) => w.distanceKm > 0)
    .map((w) => w.durationMin / w.distanceKm);

/// Сумарна тривалість тренувань [items], хв.
int totalMinutes(Iterable<Workout> items) =>
    items.map((w) => w.durationMin).fold(0, (sum, m) => sum + m);

/// Середній пульс тренувань [items] або `null` для порожнього набору.
double? averagePulse(Iterable<Workout> items) {
  final count = items.length;
  if (count == 0) return null;
  return items.map((w) => w.pulse).fold(0, (sum, p) => sum + p) / count;
}

/// Найдовше тренування за дистанцією або `null`, якщо [items] порожній.
Workout? longestByDistance(Iterable<Workout> items) => items.fold<Workout?>(
  null,
  (best, w) => best == null || w.distanceKm > best.distanceKm ? w : best,
);

/// Групує тренування [items] за видом активності.
Map<String, List<Workout>> groupByActivity(Iterable<Workout> items) {
  final groups = <String, List<Workout>>{};
  for (final w in items) {
    groups.putIfAbsent(w.activity, () => []).add(w);
  }
  return groups;
}

/// Підсумок по одній групі: вид, кількість, хвилини, кілометри.
typedef ActivitySummary = ({
  String activity,
  int count,
  int minutes,
  double km,
});

/// Рахує підсумок для кожної групи з [groups].
List<ActivitySummary> summarize(Map<String, List<Workout>> groups) => [
  for (final MapEntry(key: activity, value: list) in groups.entries)
    (
      activity: activity,
      count: list.length,
      minutes: totalMinutes(list),
      km: list.fold(0.0, (sum, w) => sum + w.distanceKm),
    ),
];

/// Критерій сортування підсумків.
enum SummaryOrder {
  /// За сумарною тривалістю.
  minutes,

  /// За кількістю тренувань.
  count,
}

/// Повертає нову відсортовану копію [items].
///
/// За однакового основного критерію порядок визначає назва виду, щоб вивід
/// був стабільним. [descending] перемикає напрям основного критерію.
List<ActivitySummary> sortSummaries(
  Iterable<ActivitySummary> items, {
  SummaryOrder by = SummaryOrder.minutes,
  bool descending = true,
}) {
  int key(ActivitySummary s) => switch (by) {
    SummaryOrder.minutes => s.minutes,
    SummaryOrder.count => s.count,
  };
  final sorted = items.toList()
    ..sort((a, b) {
      final primary = descending
          ? key(b).compareTo(key(a))
          : key(a).compareTo(key(b));
      return primary != 0 ? primary : a.activity.compareTo(b.activity);
    });
  return sorted;
}

/// Будує текстовий звіт за підсумками [items].
///
/// [topCount] обмежує кількість рядків, [separator] розділяє колонки,
/// [title] друкується першим рядком.
String buildReport(
  List<ActivitySummary> items, {
  int topCount = 5,
  String separator = ' | ',
  String title = 'Підсумок за видами активності',
}) {
  final buffer = StringBuffer()
    ..writeln(title)
    ..writeln(['вид', 'к-сть', 'хв', 'км'].join(separator));
  for (final s in items.take(topCount)) {
    buffer.writeln(
      [s.activity, s.count, s.minutes, s.km.toStringAsFixed(1)].join(separator),
    );
  }
  return buffer.toString();
}

/// Повертає лічильник, який при кожному виклику збільшує захоплену змінну.
///
/// Замикання захоплює локальну змінну `count`: вона живе, доки живе
/// повернена функція, і недоступна ззовні інакше як через неї.
int Function() makeCounter() {
  var count = 0;
  return () => ++count;
}

/// Фабрика предикатів: тренування довші за [minMinutes] хвилин.
///
/// Повернена функція захоплює параметр [minMinutes].
bool Function(Workout) longerThan(int minMinutes) =>
    (w) => w.durationMin > minMinutes;

/// Шаблон дати `РРРР-ММ-ДД` з іменованими групами.
final datePattern = RegExp(r'^(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})$');

/// Чи відповідає [text] формату дати `РРРР-ММ-ДД` (без перевірки календаря).
bool hasDateFormat(String text) => datePattern.hasMatch(text);

/// Маскує день у датах усередині [text]: `2026-11-02` → `2026-11-**`.
///
/// Корисно, коли звіт показують стороннім і точні дні тренувань не потрібні.
String maskDays(String text) => text.replaceAllMapped(
  RegExp(r'(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})'),
  (m) {
    final match = m as RegExpMatch;
    return '${match.namedGroup('year')}-${match.namedGroup('month')}-**';
  },
);

/// Вік запису [w] у днях відносно дати [now].
int ageInDays(Workout w, DateTime now) => now.difference(w.date).inDays;

/// Тренування, давніші за [maxAge], відносно [now].
Iterable<Workout> olderThan(
  Iterable<Workout> items,
  DateTime now, {
  Duration maxAge = const Duration(days: 30),
}) => items.where((w) => now.difference(w.date) > maxAge);
