/// Клас тренування, переписаний на первинний конструктор (ЛР 2, п. 3).
///
/// Залишено поруч із [Training] для порівняння: поведінка та сама,
/// оголошення полів і конструктора злилися в одне.
library;

import 'diary_core.dart';

/// Тренування з первинним конструктором.
// Лінт public_member_api_docs поки не бачить документацію первинного
// конструктора (вона в коментарі класу), тому для цього рядка він вимкнений.
// ignore: public_member_api_docs
class const TrainingPrimary({
  /// Дата тренування.
  @override required final DateTime date,

  /// Вид активності.
  required final String activity,

  /// Тривалість, хв.
  required final int durationMin,

  /// Дистанція, км.
  required final double distanceKm,

  /// Середній пульс, уд./хв.
  required final int pulse,

  /// Самопочуття 1–5.
  required final int wellbeing,
}) with Dated, Recency implements Identifiable {
  @override
  String get id => '${date.isoDay}-$activity';

  /// Чи є в тренування дистанція.
  bool get hasDistance => distanceKm > 0;

  /// Середній темп, хв/км, або `null`, якщо дистанції немає.
  double? get pacePerKm => hasDistance ? durationMin / distanceKm : null;
}
