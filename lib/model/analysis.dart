import 'diary_core.dart';
import 'training.dart';

/// Підсумок тижня, що починається з [weekStart]: запис із трьох значень.
({int count, int minutes, double km}) weekStats(
  Iterable<Training> items,
  DateTime weekStart,
) {
  final week = items.where((t) => t.date.startOfWeek == weekStart);
  return (
    count: week.length,
    minutes: week.fold(0, (sum, t) => sum + t.durationMin),
    km: week.fold(0.0, (sum, t) => sum + t.distanceKm),
  );
}

/// Пульсова зона тренування: зіставлення зі зразком з охоронцем `when`.
String pulseZone(Training t) => switch (t) {
  Training(pulse: final p) when p >= 160 => 'висока',
  Training(pulse: final p) when p >= 130 => 'середня',
  _ => 'низька',
};
