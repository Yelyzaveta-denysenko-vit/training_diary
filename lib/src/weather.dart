import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Адреса відкритого API погоди Open-Meteo (ключ не потрібен).
const weatherHost = 'api.open-meteo.com';

/// Поточна погода для рішення «тренуватися надворі чи ні».
class WeatherNow {
  /// Створює знімок погоди.
  const WeatherNow({
    required this.time,
    required this.temperatureC,
    required this.windKmh,
    required this.precipitationMm,
  });

  /// Розбирає поле `current` відповіді Open-Meteo з явними приведеннями.
  factory WeatherNow.fromJson(Map<String, Object?> json) {
    final current = json['current'];
    if (current is! Map<String, Object?>) {
      throw const FormatException('у відповіді немає поля current');
    }
    try {
      return WeatherNow(
        time: DateTime.parse(current['time'] as String),
        temperatureC: (current['temperature_2m'] as num).toDouble(),
        windKmh: (current['wind_speed_10m'] as num).toDouble(),
        precipitationMm: (current['precipitation'] as num).toDouble(),
      );
    } on TypeError catch (e) {
      throw FormatException('некоректні поля погоди: $e');
    }
  }

  /// Час вимірювання (UTC).
  final DateTime time;

  /// Температура повітря, °C.
  final double temperatureC;

  /// Швидкість вітру, км/год.
  final double windKmh;

  /// Опади, мм.
  final double precipitationMm;

  /// Чи підходить погода для пробіжки надворі.
  bool get goodForRun =>
      temperatureC > -5 &&
      temperatureC < 30 &&
      windKmh < 30 &&
      precipitationMm == 0;

  @override
  String toString() =>
      '${temperatureC.toStringAsFixed(1)} °C, вітер ${windKmh.toStringAsFixed(1)} км/год, '
      'опади $precipitationMm мм';
}

/// Помилка отримання погоди з поясненням для користувача.
class WeatherException implements Exception {
  /// Створює помилку з повідомленням [message].
  const WeatherException(this.message);

  /// Що сталося.
  final String message;

  @override
  String toString() => message;
}

/// Отримує поточну погоду через [client].
///
/// Три рівні відмов: немає з'єднання, код відповіді не 2xx, некоректне тіло —
/// кожен перетворюється на [WeatherException] зі зрозумілим текстом.
Future<WeatherNow> fetchWeather(
  http.Client client, {
  double lat = 49.99,
  double lon = 36.23,
}) async {
  final uri = Uri.https(weatherHost, '/v1/forecast', {
    'latitude': '$lat',
    'longitude': '$lon',
    'current': 'temperature_2m,wind_speed_10m,precipitation',
  });
  final http.Response response;
  try {
    response = await client.get(uri).timeout(const Duration(seconds: 10));
  } on SocketException catch (e) {
    throw WeatherException('немає з\'єднання: ${e.message}');
  } on http.ClientException catch (e) {
    throw WeatherException('помилка HTTP-клієнта: ${e.message}');
  }
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw WeatherException('сервіс погоди відповів ${response.statusCode}');
  }
  try {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('очікувався JSON-об\'єкт');
    }
    return WeatherNow.fromJson(decoded);
  } on FormatException catch (e) {
    throw WeatherException('некоректна відповідь: ${e.message}');
  }
}
