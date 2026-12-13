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
}
