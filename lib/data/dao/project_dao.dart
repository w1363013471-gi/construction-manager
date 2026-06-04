import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class ProjectDao {
  final Database _db;

  ProjectDao(this._db);

  Future<List<Map<String, dynamic>>> getAll() async {
    return _db.query(
      DatabaseConstants.tableProjects,
      orderBy: '${DatabaseConstants.colUpdatedAt} DESC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    final results = await _db.query(
      DatabaseConstants.tableProjects,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> getByStatus(String status) async {
    return _db.query(
      DatabaseConstants.tableProjects,
      where: '${DatabaseConstants.colStatus} = ?',
      whereArgs: [status],
    );
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableProjects,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableProjects,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableProjects,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> search(String query) async {
    final like = '%$query%';
    return _db.query(
      DatabaseConstants.tableProjects,
      where: '${DatabaseConstants.colCommunityName} LIKE ? OR '
          '${DatabaseConstants.colBuildingNumber} LIKE ? OR '
          '${DatabaseConstants.colRoomNumber} LIKE ? OR '
          '${DatabaseConstants.colOwnerName} LIKE ?',
      whereArgs: [like, like, like, like],
    );
  }
}
