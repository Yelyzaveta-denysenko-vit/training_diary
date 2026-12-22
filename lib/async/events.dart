import 'dart:async';

/// Подія щоденника: що сталося з тренуванням.
typedef DiaryEvent = ({String kind, String trainingId});

/// Джерело подій щоденника на базі [StreamController] (ЛР 3, п. 9).
class DiaryEvents {
  final _controller = StreamController<DiaryEvent>();

  /// Потік подій (одноразова підписка).
  Stream<DiaryEvent> get stream => _controller.stream;

  /// Додає подію [kind] для тренування [trainingId].
  void add(String kind, String trainingId) =>
      _controller.add((kind: kind, trainingId: trainingId));

  /// Додає помилку в потік.
  void addError(Object error) => _controller.addError(error);

  /// Закриває потік; після цього додавати події не можна.
  Future<void> close() => _controller.close();
}
