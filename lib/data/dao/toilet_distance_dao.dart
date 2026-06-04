import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class ToiletDistanceDao {
  final Database _db;

  ToiletDistanceDao(this._db);

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tableToiletDistances,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
      orderBy: '${DatabaseConstants.colCreatedAt} DESC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    final results = await _db.query(
      DatabaseConstants.tableToiletDistances,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableToiletDistances,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableToiletDistances,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableToiletDistances,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> search(String query) async {
    final like = '%$query%';
    return _db.query(
      DatabaseConstants.tableToiletDistances,
      where: '${DatabaseConstants.colBathroomName} LIKE ?',
      whereArgs: [like],
    );
  }
}
