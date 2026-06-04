import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class ProgressNodeDao {
  final Database _db;

  ProgressNodeDao(this._db);

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tableProgressNodes,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
      orderBy: '${DatabaseConstants.colSortOrder} ASC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    final results = await _db.query(
      DatabaseConstants.tableProgressNodes,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableProgressNodes,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableProgressNodes,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableProgressNodes,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteByProjectId(String projectId) async {
    await _db.delete(
      DatabaseConstants.tableProgressNodes,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
    );
  }

  Future<void> insertAll(List<Map<String, dynamic>> rows) async {
    final batch = _db.batch();
    for (final row in rows) {
      batch.insert(
        DatabaseConstants.tableProgressNodes,
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}
