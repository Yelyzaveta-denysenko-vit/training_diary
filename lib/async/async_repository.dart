/// Асинхронне сховище сутностей з імітованою затримкою (ЛР 3, п. 2).
library;

/// Затримка однієї операції сховища.
const storageDelay = Duration(milliseconds: 300);

/// Сховище, де кожна операція повертає [Future].
///
/// Ідентифікатор сутності обчислює функція [idOf], тож сховище працює з
/// будь-яким типом без змін у самому класі сутності.
class AsyncRepository<T> {
  /// Створює порожнє сховище з функцією отримання ідентифікатора [idOf].
  AsyncRepository(this.idOf);

  /// Повертає ідентифікатор сутності.
  final String Function(T item) idOf;

  final Map<String, T> _items = {};

  /// Зберігає [item]; повертає його ідентифікатор.
  Future<String> save(T item) async {
    await Future<void>.delayed(storageDelay);
    final id = idOf(item);
    _items[id] = item;
    return id;
  }

  /// Завантажує сутність за [id] або повертає `null`.
  Future<T?> load(String id) async {
    await Future<void>.delayed(storageDelay);
    return _items[id];
  }

  /// Видаляє сутність за [id]; кидає [StateError], якщо її немає.
  Future<void> delete(String id) async {
    await Future<void>.delayed(storageDelay);
    if (_items.remove(id) == null) {
      throw StateError('немає сутності з id $id');
    }
  }

  /// Кількість збережених сутностей (синхронно, без затримки).
  int get length => _items.length;
}
