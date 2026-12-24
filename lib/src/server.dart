import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../model/training.dart';
import 'training_json.dart';

/// Заголовки JSON-відповіді з явним кодуванням UTF-8.
const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

Response _json(Object? body, {int status = 200}) =>
    Response(status, body: jsonEncode(body), headers: jsonHeaders);

/// Маршрути HTTP-сервісу щоденника над списком [items] (ЛР 4, п. 14).
///
/// - `GET /items?activity=біг&min_minutes=30` — перелік з фільтрами;
/// - `GET /items/<id>` — одне тренування або 404;
/// - `POST /items` — додати тренування з JSON-тіла, 400 на некоректне тіло.
Router buildRouter(List<Training> items) {
  final router = Router()
    ..get('/items', (Request request) {
      final q = request.url.queryParameters;
      final activity = q['activity'];
      final minMinutes = int.tryParse(q['min_minutes'] ?? '');
      if (q.containsKey('min_minutes') && minMinutes == null) {
        return _json({
          'error': 'min_minutes має бути цілим числом',
        }, status: 400);
      }
      final result = items
          .where((t) => activity == null || t.activity == activity)
          .where((t) => minMinutes == null || t.durationMin >= minMinutes)
          .map((t) => {'id': t.id, ...t.toJson()})
          .toList();
      return _json(result);
    })
    ..get('/items/<id>', (Request request, String id) {
      final decoded = Uri.decodeComponent(id);
      for (final t in items) {
        if (t.id == decoded) return _json({'id': t.id, ...t.toJson()});
      }
      return _json({'error': 'тренування $decoded не знайдено'}, status: 404);
    })
    ..post('/items', (Request request) async {
      final Training training;
      try {
        final body = jsonDecode(await request.readAsString());
        if (body is! Map<String, Object?>) {
          throw const FormatException('тіло має бути JSON-об\'єктом');
        }
        training = trainingFromJson(body);
      } on FormatException catch (e) {
        return _json({'error': 'некоректне тіло: ${e.message}'}, status: 400);
      }
      items.add(training);
      return _json({'id': training.id, ...training.toJson()}, status: 201);
    });
  return router;
}

/// Повний обробник: журналювання запитів + маршрути.
Handler buildHandler(List<Training> items, {void Function(String)? log}) =>
    const Pipeline()
        .addMiddleware(
          logRequests(logger: (msg, isError) => (log ?? print)(msg)),
        )
        .addHandler(buildRouter(items).call);
