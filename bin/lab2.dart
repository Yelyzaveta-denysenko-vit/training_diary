import 'package:training_diary/model/activity.dart';
import 'package:training_diary/model/training.dart';
import 'package:training_diary/workout.dart' show rawWorkouts;

void main() {
  final trainings = rawWorkouts.map(Training.tryParse).nonNulls.toList();
  print('Розібрано ${trainings.length} з ${rawWorkouts.length} рядків');
  trainings.take(3).forEach(print);

  try {
    Training.fromCsv('2026-11-25;біг;38;6.8;155');
  } on TrainingFormatException catch (e) {
    print(e);
  }

  // Фабричний конструктор з кешем.
  final line = rawWorkouts.first;
  print(
    'Той самий об\'єкт з кешу: ${identical(Training.cached(line), Training.cached(line))}',
  );

  // Порівняння за значенням: два окремо розібрані однакові рядки.
  final a = Training.fromCsv(line);
  final b = Training.fromCsv(line);
  print(
    'identical: ${identical(a, b)}, ==: ${a == b}, розмір Set: ${{a, b}.length}',
  );

  // Запечатана ієрархія і switch без default.
  for (final t in trainings.take(5)) {
    final kind = Activity.byName(t.activity);
    if (kind == null) continue;
    final kcal = (kind.kcalPerMinute() * t.durationMin).round();
    print(
      '${t.activity}: ~$kcal ккал, відпочинок ${restHours(kind)} год, '
      'самопочуття «${Wellbeing.fromScore(t.wellbeing).label}»',
    );
  }
}
