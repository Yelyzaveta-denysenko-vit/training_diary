import 'dart:io';

import 'package:shelf/shelf_io.dart' as io;
import 'package:training_diary/training_diary.dart';
import 'package:training_diary/workout.dart' show rawWorkouts;

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final items = rawWorkouts.map(Training.tryParse).nonNulls.toList();
  final server = await io.serve(buildHandler(items), 'localhost', port);
  print('Сервіс щоденника: http://${server.address.host}:${server.port}/items');
}
