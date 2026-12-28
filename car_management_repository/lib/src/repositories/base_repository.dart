abstract class BaseRepository<T, ID> {
  Future<List<T>> getAll();

  Future<T?> getById(ID id);

  Future<T> create(T item);

  Future<T> update(ID id, T item);

  Future<void> delete(ID id);
}

abstract class BaseRepositoryForVehicle<T, ID> extends BaseRepository<T, ID> {
  Future<List<T>> getByVehicleId(String vehicleId);
}