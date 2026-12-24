import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:training_diary/training_diary.dart';

void main() {
  late Handler handler;
  late List<String> log;

  setUp(() {
    log = [];
    handler = buildHandler([
      Training.fromCsv('2026-11-02;біг;35;6.2;152;4'),
      Training.fromCsv('2026-11-07;йога;60;0;96;5'),
    ], log: log.add);
  });

  Future<Response> send(String method, String path, [String? body]) async =>
      await handler(
        Request(method, Uri.parse('http://localhost$path'), body: body),
      );

  group('HTTP-сервіс', () {
    test('GET /items з фільтром activity', () async {
      final r = await send(
        'GET',
        '/items?activity=${Uri.encodeQueryComponent('йога')}',
      );
      expect(r.statusCode, 200);
      expect(r.headers['content-type'], contains('charset=utf-8'));
      final list = jsonDecode(await r.readAsString()) as List<Object?>;
      expect(list, hasLength(1));
    });

    test('GET /items/<id> для неіснуючого — 404', () async {
      expect((await send('GET', '/items/nope')).statusCode, 404);
    });

    test('POST /items з коректним тілом — 201', () async {
      final r = await send(
        'POST',
        '/items',
        jsonEncode({
          'date': '2026-12-24',
          'activity': 'біг',
          'durationMin': 30,
          'distanceKm': 5,
          'pulse': 150,
          'wellbeing': 4,
        }),
      );
      expect(r.statusCode, 201);
    });

    test('POST /items з некоректним тілом — 400', () async {
      expect((await send('POST', '/items', 'not json')).statusCode, 400);
    });

    test('middleware журналює кожен запит', () async {
      await send('GET', '/items');
      expect(log.single, contains('[200]'));
    });
  });
}
