import 'package:training_diary/model/activity.dart';
import 'package:training_diary/model/analysis.dart';
import 'package:training_diary/model/diary_core.dart';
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

  // Узагальнене сховище, домішка, розширення, запис і зіставлення зі зразком.
  final repo = Repository<Training>();
  trainings.forEach(repo.add);
  final now = DateTime(2026, 11, 30);
  print(
    'У сховищі ${repo.length}, за останній тиждень: '
    '${repo.where((t) => t.isRecent(now)).length}',
  );
  final scale = BodyMeasurement(
    date: DateTime(2026, 11, 29),
    weightKg: 61.5,
    restingPulse: 58,
  );
  print(
    'Вимірювання ${scale.id}: ${scale.ageInDays(now)} дн. тому, '
    'вихідний: ${scale.date.isWeekend}',
  );
  final (:count, :minutes, :km) = weekStats(trainings, DateTime(2026, 11, 2));
  print(
    'Тиждень з 02.11: $count тренувань, $minutes хв, ${km.toStringAsFixed(1)} км',
  );
  for (final t in trainings.take(4)) {
    print('${t.id}: пульс ${t.pulse} — зона ${pulseZone(t)}');
  }
}
