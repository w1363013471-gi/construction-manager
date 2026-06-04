import '../../models/material_order.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/material_order_dao.dart';

class MaterialRepository {
  final MaterialOrderDao dao;

  MaterialRepository({required this.dao});

  Future<List<MaterialOrder>> getAll() async {
    final rows = await dao.getAll();
    return rows.map((m) => MaterialOrder.fromMap(m)).toList();
  }

  Future<MaterialOrder?> getById(String id) async {
    final row = await dao.getById(id);
    if (row == null) return null;
    return MaterialOrder.fromMap(row);
  }

  Future<List<MaterialOrder>> getByProjectId(String projectId) async {
    final rows = await dao.getByProjectId(projectId);
    return rows.map((m) => MaterialOrder.fromMap(m)).toList();
  }

  Future<List<MaterialOrder>> getByCategory(String category) async {
    final rows = await dao.getByCategory(category);
    return rows.map((m) => MaterialOrder.fromMap(m)).toList();
  }

  Future<List<MaterialOrder>> getByStatus(String status) async {
    final rows = await dao.getByStatus(status);
    return rows.map((m) => MaterialOrder.fromMap(m)).toList();
  }

  Future<List<MaterialOrder>> search(String query) async {
    final rows = await dao.search(query);
    return rows.map((m) => MaterialOrder.fromMap(m)).toList();
  }

  Future<MaterialOrder> insert(MaterialOrder order) async {
    final now = AppDateUtils.now();
    final id = order.id.isEmpty ? UuidUtils.generate() : order.id;
    final row = order.copyWith(
      id: id,
      createdAt: now,
      updatedAt: now,
    ).toMap();
    await dao.insert(row);
    return MaterialOrder.fromMap(row);
  }

  Future<MaterialOrder> update(MaterialOrder order) async {
    final now = AppDateUtils.now();
    final row = order.copyWith(updatedAt: now).toMap();
    await dao.update(row);
    return MaterialOrder.fromMap(row);
  }

  Future<void> delete(String id) async {
    await dao.delete(id);
  }
}
