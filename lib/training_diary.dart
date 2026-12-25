/// Щоденник тренувань: публічний фасад пакета (ЛР 4).
///
/// Код ЛР 1–3 лишається у своїх файлах для порівняння реалізацій; нова логіка
/// ЛР 4 живе в `lib/src/` і доступна лише через цей файл.
library;

export 'model/training.dart' show Training, TrainingFormatException;
export 'src/cli.dart';
export 'src/csv_stats.dart';
export 'src/server.dart';
export 'src/storage.dart';
export 'src/training_json.dart';
export 'src/weather.dart';
