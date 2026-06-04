import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class MaterialOrderDao {
  final Database _db;

  MaterialOrderDao(this._db);

  Future<List<Map<String, dynamic>>> getAll() async {
    return _db.query(
      DatabaseConstants.tableMaterialOrders,
      orderBy: '${DatabaseConstants.colOrderDate} DESC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    return _db.query(
      DatabaseConstants.tableMaterialOrders,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    ).then((rows) => rows.isNotEmpty ? rows.first : null);
  }

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tableMaterialOrders,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
      orderBy: '${DatabaseConstants.colOrderDate} DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getByCategory(String category) async {
    return _db.query(
      DatabaseConstants.tableMaterialOrders,
      where: '${DatabaseConstants.colCategory} = ?',
      whereArgs: [category],
      orderBy: '${DatabaseConstants.colOrderDate} DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getByStatus(String status) async {
    return _db.query(
      DatabaseConstants.tableMaterialOrders,
      where: '${DatabaseConstants.colStatus} = ?',
      whereArgs: [status],
      orderBy: '${DatabaseConstants.colOrderDate} DESC',
    );
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableMaterialOrders,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableMaterialOrders,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableMaterialOrders,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> search(String query) async {
    return _db.query(
      DatabaseConstants.tableMaterialOrders,
      where: '${DatabaseConstants.colMaterialName} LIKE ? OR ${DatabaseConstants.colSupplier} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: '${DatabaseConstants.colOrderDate} DESC',
    );
  }
}
