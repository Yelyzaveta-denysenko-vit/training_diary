import 'package:training_diary/model/training.dart';
import 'package:training_diary/model/training_primary.dart';

void main() {
  final a = Training.fromCsv('2026-11-02;біг;35;6.2;152;4');
  final b = TrainingPrimary(
    date: a.date,
    activity: a.activity,
    durationMin: a.durationMin,
    distanceKm: a.distanceKm,
    pulse: a.pulse,
    wellbeing: a.wellbeing,
  );
  print('id: ${a.id} | ${b.id}');
  print('темп: ${a.pacePerKm} | ${b.pacePerKm}');
  print(
    'вік на 30.11: ${a.ageInDays(DateTime(2026, 11, 30))} | '
    '${b.ageInDays(DateTime(2026, 11, 30))}',
  );
}
