import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class PhotoDao {
  final Database _db;

  PhotoDao(this._db);

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tablePhotos,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
      orderBy: '${DatabaseConstants.colTakenAt} DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getByProjectIdAndCategory(
    String projectId,
    String category,
  ) async {
    return _db.query(
      DatabaseConstants.tablePhotos,
      where: '${DatabaseConstants.colProjectId} = ? AND ${DatabaseConstants.colCategory} = ?',
      whereArgs: [projectId, category],
      orderBy: '${DatabaseConstants.colTakenAt} DESC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    return _db.query(
      DatabaseConstants.tablePhotos,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    ).then((rows) => rows.isNotEmpty ? rows.first : null);
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tablePhotos,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tablePhotos,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tablePhotos,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteByProjectId(String projectId) async {
    await _db.delete(
      DatabaseConstants.tablePhotos,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
    );
  }
}
