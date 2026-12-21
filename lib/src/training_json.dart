import '../model/training.dart';

/// Серіалізація тренування в JSON і назад (ЛР 4, п. 9).
///
/// Без кодогенерації: кожне поле перетворюється вручну з явним приведенням
/// типу, щоб помилка в даних давала зрозумілий виняток.
extension TrainingJson on Training {
  /// Перетворює тренування на карту, придатну для `jsonEncode`.
  Map<String, Object?> toJson() => {
    'date': isoDate,
    'activity': activity,
    'durationMin': durationMin,
    'distanceKm': distanceKm,
    'pulse': pulse,
    'wellbeing': wellbeing,
  };
}

/// Створює [Training] з карти, яку повернув `jsonDecode`.
///
/// Кидає [FormatException], якщо поля бракує або тип не той.
Training trainingFromJson(Map<String, Object?> json) {
  try {
    return Training(
      date: DateTime.parse(json['date'] as String),
      activity: json['activity'] as String,
      durationMin: json['durationMin'] as int,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      pulse: json['pulse'] as int,
      wellbeing: json['wellbeing'] as int,
    );
  } on TypeError catch (e) {
    throw FormatException('некоректне тренування в JSON: $e');
  }
}
