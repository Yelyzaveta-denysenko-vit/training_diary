import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:training_diary/training_diary.dart';

const okBody =
    '{"current":{"time":"2026-12-23T21:45","temperature_2m":1.4,'
    '"wind_speed_10m":8.9,"precipitation":0.0}}';

void main() {
  group('fetchWeather (мережу підмінено MockClient)', () {
    test('успішна відповідь перетворюється на WeatherNow', () async {
      final client = MockClient((_) async => http.Response(okBody, 200));
      final w = await fetchWeather(client);
      expect(w.temperatureC, 1.4);
      expect(w.goodForRun, isTrue);
    });

    test('код 500 дає WeatherException', () async {
      final client = MockClient((_) async => http.Response('oops', 500));
      expect(fetchWeather(client), throwsA(isA<WeatherException>()));
    });

    test('некоректне тіло дає WeatherException', () async {
      final client = MockClient((_) async => http.Response('not json', 200));
      expect(fetchWeather(client), throwsA(isA<WeatherException>()));
    });

    test('помилка з\'єднання дає WeatherException', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('offline'),
      );
      expect(fetchWeather(client), throwsA(isA<WeatherException>()));
    });
  });
}
