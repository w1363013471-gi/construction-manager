import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class WorkerDao {
  final Database _db;

  WorkerDao(this._db);

  Future<List<Map<String, dynamic>>> getAll() async {
    return _db.query(DatabaseConstants.tableWorkers);
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    final results = await _db.query(
      DatabaseConstants.tableWorkers,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> getByTrade(String trade) async {
    return _db.query(
      DatabaseConstants.tableWorkers,
      where: '${DatabaseConstants.colTrade} = ?',
      whereArgs: [trade],
    );
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableWorkers,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableWorkers,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableWorkers,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> search(String query) async {
    final like = '%$query%';
    return _db.query(
      DatabaseConstants.tableWorkers,
      where: '${DatabaseConstants.colName} LIKE ? OR '
          '${DatabaseConstants.colPhone} LIKE ?',
      whereArgs: [like, like],
    );
  }
}
