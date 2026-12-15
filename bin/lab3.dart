import 'package:training_diary/async/timing.dart';

Future<void> main() async {
  final sequential = await runSequential();
  final concurrent = await runConcurrent();
  print('Послідовно: ${sequential.inMilliseconds} мс');
  print('Одночасно (Future.wait): ${concurrent.inMilliseconds} мс');
}
