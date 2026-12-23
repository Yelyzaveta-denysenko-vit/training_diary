/// Спільні типи моделі щоденника (ЛР 2, п. 7–9, 11–12).
library;

/// Сутність, яка вміє повідомити власний ідентифікатор.
abstract interface class Identifiable {
  /// Унікальний ідентифікатор у межах сховища.
  String get id;
}

/// Сутність, прив'язана до дати (лише контракт: абстрактний гетер).
mixin Dated {
  /// Дата запису.
  DateTime get date;
}

/// Поведінка «наскільки давній запис» для будь-якої датованої сутності.
///
/// `on Dated` звужує, куди домішку можна підмішати, і дає доступ до `date`.
mixin Recency on Dated {
  /// Вік запису в днях відносно [now].
  int ageInDays(DateTime now) => now.difference(date).inDays;

  /// Чи запис не старший за [days] днів.
  bool isRecent(DateTime now, {int days = 7}) => ageInDays(now) <= days;
}

/// Корисні для щоденника дії з датами.
extension DiaryDate on DateTime {
  /// Дата у вигляді `РРРР-ММ-ДД`.
  String get isoDay => toIso8601String().substring(0, 10);

  /// Чи це субота або неділя.
  bool get isWeekend =>
      weekday == DateTime.saturday || weekday == DateTime.sunday;

  /// Понеділок того самого тижня (без часу).
  DateTime get startOfWeek =>
      DateTime(year, month, day).subtract(Duration(days: weekday - 1));
}

/// Узагальнене сховище в пам'яті.
///
/// Обмеження `T extends Identifiable` гарантує, що в кожного елемента є `id`,
/// тому сховище може індексувати елементи без зовнішньої функції ключа.
class Repository<T extends Identifiable> {
  final Map<String, T> _items = {};

  /// Додає або замінює [item] за його `id`.
  void add(T item) => _items[item.id] = item;

  /// Елемент за [id] або `null`.
  T? findById(String id) => _items[id];

  /// Елементи, що задовольняють [test].
  Iterable<T> where(bool Function(T) test) => _items.values.where(test);

  /// Кількість елементів.
  int get length => _items.length;
}

/// Вимірювання тіла: вага і пульс спокою. Не тренування, але теж датоване.
class BodyMeasurement with Dated, Recency implements Identifiable {
  /// Створює вимірювання.
  const BodyMeasurement({
    required this.date,
    required this.weightKg,
    required this.restingPulse,
  });

  @override
  final DateTime date;

  /// Вага, кг.
  final double weightKg;

  /// Пульс у спокої, уд./хв.
  final int restingPulse;

  @override
  String get id => 'm-${date.isoDay}';
}
