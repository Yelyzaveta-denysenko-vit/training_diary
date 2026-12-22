/// Види активності та самопочуття (ЛР 2, п. 5, 6, 10).
library;

/// Вид активності тренування. Запечатаний: усі підтипи — у цьому файлі.
sealed class Activity {
  const Activity(this.name);

  /// Назва українською, як у вхідних рядках.
  final String name;

  /// Орієнтовні витрати енергії, ккал за хвилину (поліморфний метод).
  double kcalPerMinute();

  /// Повертає вид за назвою з рядка або `null`, якщо назва невідома.
  static Activity? byName(String name) => switch (name) {
    'біг' => const Running(),
    'велосипед' => const Cycling(),
    'плавання' => const Swimming(),
    'йога' => const Yoga(),
    'ходьба' => const Walking(),
    _ => null,
  };
}

/// Біг.
final class Running extends Activity {
  /// Створює вид «біг».
  const Running() : super('біг');

  @override
  double kcalPerMinute() => 10;
}

/// Велосипед.
final class Cycling extends Activity {
  /// Створює вид «велосипед».
  const Cycling() : super('велосипед');

  @override
  double kcalPerMinute() => 8;
}

/// Плавання.
final class Swimming extends Activity {
  /// Створює вид «плавання».
  const Swimming() : super('плавання');

  @override
  double kcalPerMinute() => 9;
}

/// Йога.
final class Yoga extends Activity {
  /// Створює вид «йога».
  const Yoga() : super('йога');

  @override
  double kcalPerMinute() => 3;
}

/// Ходьба.
final class Walking extends Activity {
  /// Створює вид «ходьба».
  const Walking() : super('ходьба');

  @override
  double kcalPerMinute() => 4;
}

/// Рекомендований відпочинок після тренування, год.
///
/// `switch` без `default`: компілятор перевіряє, що враховано всі підтипи.
int restHours(Activity a) => switch (a) {
  Running() => 24,
  Cycling() => 24,
  Swimming() => 12,
  Yoga() => 0,
  Walking() => 0,
};

/// Самопочуття за шкалою 1–5 з підписом.
enum Wellbeing {
  /// 1 бал.
  awful(1, 'дуже погано'),

  /// 2 бали.
  bad(2, 'погано'),

  /// 3 бали.
  normal(3, 'нормально'),

  /// 4 бали.
  good(4, 'добре'),

  /// 5 балів.
  great(5, 'відмінно');

  const Wellbeing(this.score, this.label);

  /// Оцінка 1–5.
  final int score;

  /// Підпис для звіту.
  final String label;

  /// Чи варто зменшити навантаження наступного разу.
  bool get needsRest => score <= 2;

  /// Значення за оцінкою [score]; кидає [ArgumentError] поза шкалою.
  static Wellbeing fromScore(int score) => values.firstWhere(
    (w) => w.score == score,
    orElse: () => throw ArgumentError.value(score, 'score', 'поза шкалою 1–5'),
  );
}
