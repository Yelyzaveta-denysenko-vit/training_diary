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
}
