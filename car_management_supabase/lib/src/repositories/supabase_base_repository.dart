import 'package:car_management_repository/car_management_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef SupabaseRowEncoder<T> = Map<String, dynamic> Function(T item);
typedef SupabaseRowDecoder<T> = T Function(Map<String, dynamic> row);
typedef RepositoryIdSelector<T> = String Function(T item);

class SupabaseBaseRepository<T> implements BaseRepository<T, String> {
  const SupabaseBaseRepository({
    required this.supabase,
    required this.tableName,
    required this.idSelector,
    required this.encodeRow,
    required this.decodeRow,
  });

  final SupabaseClient supabase;
  final String tableName;
  final RepositoryIdSelector<T> idSelector;
  final SupabaseRowEncoder<T> encodeRow;
  final SupabaseRowDecoder<T> decodeRow;

  @override
  Future<List<T>> getAll() async {
    final rows = await supabase.from(tableName).select();
    return List.unmodifiable(rows.map(decodeRow));
  }

  @override
  Future<T?> getById(String id) async {
    final row = await supabase
        .from(tableName)
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : decodeRow(row);
  }

  @override
  Future<T> create(T item) async {
    final row = await supabase
        .from(tableName)
        .insert(encodeRow(item))
        .select()
        .single();
    return decodeRow(row);
  }

  @override
  Future<T> update(String id, T item) async {
    final itemId = idSelector(item);
    if (itemId != id) {
      throw ArgumentError.value(itemId, 'item', 'Item ID must match $id.');
    }

    final row = await supabase
        .from(tableName)
        .update(encodeRow(item))
        .eq('id', id)
        .select()
        .maybeSingle();
    if (row == null) {
      throw StateError('No item exists with ID $id.');
    }
    return decodeRow(row);
  }

  @override
  Future<void> delete(String id) async {
    await supabase.from(tableName).delete().eq('id', id);
  }
}

class SupabaseBaseRepositoryForVehicle<T> extends SupabaseBaseRepository<T>
    implements BaseRepositoryForVehicle<T, String> {
  const SupabaseBaseRepositoryForVehicle({
    required super.supabase,
    required super.tableName,
    required super.idSelector,
    required super.encodeRow,
    required super.decodeRow,
  });

  @override
  Future<List<T>> getByVehicleId(String vehicleId) async {
    final rows = await supabase
        .from(tableName)
        .select()
        .eq('vehicle_id', vehicleId);
    return List.unmodifiable(rows.map(decodeRow));
  }
}
