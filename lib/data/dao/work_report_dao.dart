import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class WorkReportDao {
  final Database _db;

  WorkReportDao(this._db);

  Future<List<Map<String, dynamic>>> getAll() async {
    return _db.query(
      DatabaseConstants.tableWorkReports,
      orderBy: '${DatabaseConstants.colReportDate} DESC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    final results = await _db.query(
      DatabaseConstants.tableWorkReports,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tableWorkReports,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
    );
  }

  Future<List<Map<String, dynamic>>> getByWorkerId(String workerId) async {
    return _db.query(
      DatabaseConstants.tableWorkReports,
      where: '${DatabaseConstants.colWorkerId} = ?',
      whereArgs: [workerId],
    );
  }

  Future<List<Map<String, dynamic>>> getByDateRange(
      String start, String end) async {
    return _db.query(
      DatabaseConstants.tableWorkReports,
      where: '${DatabaseConstants.colReportDate} >= ? AND '
          '${DatabaseConstants.colReportDate} <= ?',
      whereArgs: [start, end],
    );
  }

  Future<List<Map<String, dynamic>>> getByMonth(String yearMonth) async {
    return _db.query(
      DatabaseConstants.tableWorkReports,
      where: '${DatabaseConstants.colReportDate} LIKE ?',
      whereArgs: ['$yearMonth%'],
    );
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableWorkReports,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableWorkReports,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableWorkReports,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
