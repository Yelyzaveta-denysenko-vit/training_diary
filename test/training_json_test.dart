import 'dart:convert';

import 'package:test/test.dart';
import 'package:training_diary/training_diary.dart';

void main() {
  final rex = Training(
    date: DateTime(2026, 11, 2),
    activity: 'біг',
    durationMin: 35,
    distanceKm: 6.2,
    pulse: 152,
    wellbeing: 4,
  );

  group('JSON', () {
    test(
      'toJson -> jsonEncode -> jsonDecode -> fromJson дає рівний об\'єкт',
      () {
        final text = jsonEncode(rex.toJson());
        final back = trainingFromJson(jsonDecode(text) as Map<String, Object?>);
        expect(back, equals(rex));
      },
    );

    test('ціла дистанція в JSON читається як double', () {
      final json = rex.toJson()..['distanceKm'] = 6;
      expect(trainingFromJson(json).distanceKm, 6.0);
    });

    test('поле не того типу дає FormatException', () {
      final json = rex.toJson()..['pulse'] = 'високий';
      expect(() => trainingFromJson(json), throwsFormatException);
    });
  });
}
