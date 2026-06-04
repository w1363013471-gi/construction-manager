import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class BathroomFixtureDao {
  final Database _db;

  BathroomFixtureDao(this._db);

  Future<List<Map<String, dynamic>>> getAll() async {
    return _db.query(DatabaseConstants.tableBathroomFixtures);
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    return _db.query(
      DatabaseConstants.tableBathroomFixtures,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    ).then((rows) => rows.isNotEmpty ? rows.first : null);
  }

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tableBathroomFixtures,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
    );
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableBathroomFixtures,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableBathroomFixtures,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableBathroomFixtures,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
