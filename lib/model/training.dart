/// Об'єктна модель щоденника тренувань (ЛР 2).
///
/// Функції ЛР 1 у `workout.dart` лишаються без змін, щоб у звіті до ЛР 2 можна
/// було порівняти дві реалізації.
library;

import '../workout.dart'
    show fieldCount, fieldSeparator, parseLine, parseStrictDate;
import 'diary_core.dart';

/// Помилка розбору рядка у [Training.fromCsv].
class TrainingFormatException implements Exception {
  /// Створює помилку з поясненням [message] для рядка [line].
  const TrainingFormatException(this.message, this.line);

  /// Що саме не так із рядком.
  final String message;

  /// Вихідний рядок.
  final String line;

  @override
  String toString() => 'TrainingFormatException: $message («$line»)';
}

/// Одне тренування: дата, вид активності, тривалість, дистанція, пульс,
/// самопочуття. Об'єкт незмінний.
class Training with Dated, Recency implements Identifiable {
  /// Створює тренування з уже перевірених значень.
  const Training({
    required this.date,
    required this.activity,
    required this.durationMin,
    required this.distanceKm,
    required this.pulse,
    required this.wellbeing,
  });

  /// Розбирає рядок формату ЛР 1: `дата;вид;хв;км;пульс;самопочуття`.
  ///
  /// Кидає [TrainingFormatException], якщо рядок пошкоджений. На відміну від
  /// `parseLine` з ЛР 1 конструктор не може повернути `null`, тому помилка
  /// повідомляється винятком; безпечний варіант — [Training.tryParse].
  factory Training.fromCsv(String line) {
    final fields = line.split(fieldSeparator).map((f) => f.trim()).toList();
    if (fields.length != fieldCount) {
      throw TrainingFormatException(
        'очікувалося $fieldCount полів, отримано ${fields.length}',
        line,
      );
    }
    final date = parseStrictDate(fields[0]);
    if (date == null) {
      throw TrainingFormatException('некоректна дата', line);
    }
    final duration = int.tryParse(fields[2]);
    final distance = double.tryParse(fields[3]);
    final pulse = int.tryParse(fields[4]);
    final wellbeing = int.tryParse(fields[5]);
    if (duration == null ||
        distance == null ||
        pulse == null ||
        wellbeing == null) {
      throw TrainingFormatException('нечислове значення', line);
    }
    return Training(
      date: date,
      activity: fields[1],
      durationMin: duration,
      distanceKm: distance,
      pulse: pulse,
      wellbeing: wellbeing,
    );
  }

  /// Повертає раніше розібране тренування для того самого рядка [line].
  ///
  /// Фабричний конструктор з кешем: повторний розбір однакового рядка не
  /// створює новий об'єкт, а повертає наявний.
  factory Training.cached(String line) =>
      _cache.putIfAbsent(line, () => Training.fromCsv(line));

  static final Map<String, Training> _cache = {};

  /// Як [Training.fromCsv], але для пошкодженого рядка повертає `null`.
  ///
  /// Спирається на `parseLine` з ЛР 1, тож обходиться без try/catch.
  static Training? tryParse(String line) {
    final w = parseLine(line).workout;
    if (w == null) return null;
    return Training(
      date: w.date,
      activity: w.activity,
      durationMin: w.durationMin,
      distanceKm: w.distanceKm,
      pulse: w.pulse,
      wellbeing: w.wellbeing,
    );
  }

  /// Дата тренування.
  @override
  final DateTime date;

  @override
  String get id => '$isoDate-$activity';

  /// Вид активності, наприклад «біг».
  final String activity;

  /// Тривалість, хв.
  final int durationMin;

  /// Дистанція, км; 0 для занять без дистанції (йога).
  final double distanceKm;

  /// Середній пульс, уд./хв.
  final int pulse;

  /// Самопочуття за шкалою 1–5.
  final int wellbeing;

  /// Чи є в тренування дистанція.
  bool get hasDistance => distanceKm > 0;

  /// Середній темп, хв/км, або `null`, якщо дистанції немає.
  double? get pacePerKm => hasDistance ? durationMin / distanceKm : null;

  /// Дата у вигляді `РРРР-ММ-ДД`.
  String get isoDate => date.toIso8601String().substring(0, 10);

  @override
  bool operator ==(Object other) =>
      other is Training &&
      other.date == date &&
      other.activity == activity &&
      other.durationMin == durationMin &&
      other.distanceKm == distanceKm &&
      other.pulse == pulse &&
      other.wellbeing == wellbeing;

  @override
  int get hashCode =>
      Object.hash(date, activity, durationMin, distanceKm, pulse, wellbeing);

  @override
  String toString() =>
      'Training($isoDate, $activity, $durationMin хв, $distanceKm км, '
      'пульс $pulse, самопочуття $wellbeing)';
}
