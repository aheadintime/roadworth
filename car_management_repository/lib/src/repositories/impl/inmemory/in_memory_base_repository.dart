import '../../base_repository.dart';

class InMemoryBaseRepository<T, ID> implements BaseRepository<T, ID> {
  InMemoryBaseRepository({
    required this.idSelector,
    Iterable<T> initialItems = const [],
  }) {
    for (final item in initialItems) {
      final id = idSelector(item);
      if (_items.containsKey(id)) {
        throw StateError('Duplicate item ID: $id');
      }
      _items[id] = item;
    }
  }

  final ID Function(T item) idSelector;
  final Map<ID, T> _items = {};

  @override
  Future<List<T>> getAll() async => List<T>.unmodifiable(_items.values);

  @override
  Future<T?> getById(ID id) async => _items[id];

  @override
  Future<T> create(T item) async {
    final id = idSelector(item);
    if (_items.containsKey(id)) {
      throw StateError('An item with ID $id already exists.');
    }
    _items[id] = item;
    return item;
  }

  @override
  Future<T> update(ID id, T item) async {
    if (!_items.containsKey(id)) {
      throw StateError('No item exists with ID $id.');
    }

    final itemId = idSelector(item);
    if (itemId != id) {
      throw ArgumentError.value(itemId, 'item', 'Item ID must match $id.');
    }

    _items[id] = item;
    return item;
  }

  @override
  Future<void> delete(ID id) async {
    _items.remove(id);
  }
}

class InMemoryBaseRepositoryForVehicle<T, ID>
    extends InMemoryBaseRepository<T, ID>
    implements BaseRepositoryForVehicle<T, ID> {
  InMemoryBaseRepositoryForVehicle({
    required super.idSelector,
    required this.vehicleIdSelector,
    super.initialItems,
  });

  final String Function(T entity) vehicleIdSelector;

  @override
  Future<List<T>> getByVehicleId(String vehicleId) async {
    return List<T>.unmodifiable(
      (await getAll()).where((entity) => vehicleIdSelector(entity) == vehicleId),
    );
  }
}
