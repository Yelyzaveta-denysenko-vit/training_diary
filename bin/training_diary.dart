import 'package:training_diary/workout.dart';

void main() {
  final parsed = rawWorkouts.map(parseLine).toList();
  final valid = <Workout>[];
  for (final (index, result) in parsed.indexed) {
    final workout = result.workout;
    if (workout == null) {
      print('Рядок ${index + 1}: пропущено — ${result.error}');
      continue;
    }
    final problems = validate(workout);
    if (problems.isNotEmpty) {
      print(
        'Рядок ${index + 1}: не пройшов перевірку — ${problems.join('; ')}',
      );
      continue;
    }
    valid.add(workout);
  }

  print('\nКоректних тренувань: ${valid.length} з ${rawWorkouts.length}');
  print('Сумарна тривалість: ${totalMinutes(valid)} хв');
  print('Середній пульс: ${averagePulse(valid)?.toStringAsFixed(1) ?? '—'}');
  final runPaces = paces(byActivity(valid, 'біг'))
      .map((p) => p.toStringAsFixed(2));
  print('Темп бігу, хв/км: ${runPaces.join(', ')}');
  final longest = longestByDistance(valid);
  if (longest != null) {
    print('Найдовше: ${longest.activity}, ${longest.distanceKm} км');
  }

  final summaries = summarize(groupByActivity(valid));
  print('');
  print(buildReport(sortSummaries(summaries)));
  print(
    buildReport(
      sortSummaries(summaries, by: SummaryOrder.count, descending: false),
      topCount: 3,
      separator: ' ; ',
      title: 'Три найрідші види',
    ),
  );

  // Замикання: лічильник оброблених записів і фабрика предикатів.
  final counter = makeCounter();
  for (final _ in valid) {
    counter();
  }
  print('Оброблено записів лічильником: ${counter() - 1}');
  print('Довших за годину: ${valid.where(longerThan(60)).length}');

  // Регулярний вираз з іменованими групами і маскування.
  print(
    'Формат дати першого рядка: ${hasDateFormat(rawWorkouts.first.split(';').first)}',
  );
  print('Замасковано: ${maskDays(rawWorkouts.first)}');

  // Арифметика дат: вік записів відносно фіксованої дати звіту.
  final reportDate = DateTime(2026, 12, 21);
  print('Вік першого запису: ${ageInDays(valid.first, reportDate)} дн.');
  print('Записів, давніших за 30 днів: ${olderThan(valid, reportDate).length}');
}
