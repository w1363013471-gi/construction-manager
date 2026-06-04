import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class ExpenseDao {
  final Database _db;

  ExpenseDao(this._db);

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tableExpenses,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
      orderBy: '${DatabaseConstants.colExpenseDate} DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    return _db.query(
      DatabaseConstants.tableExpenses,
      orderBy: '${DatabaseConstants.colExpenseDate} DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getByCategory(String category) async {
    return _db.query(
      DatabaseConstants.tableExpenses,
      where: '${DatabaseConstants.colCategory} = ?',
      whereArgs: [category],
      orderBy: '${DatabaseConstants.colExpenseDate} DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getByDateRange(String start, String end) async {
    return _db.query(
      DatabaseConstants.tableExpenses,
      where: '${DatabaseConstants.colExpenseDate} >= ? AND ${DatabaseConstants.colExpenseDate} <= ?',
      whereArgs: [start, end],
      orderBy: '${DatabaseConstants.colExpenseDate} DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getByMonth(String yearMonth) async {
    return _db.query(
      DatabaseConstants.tableExpenses,
      where: '${DatabaseConstants.colExpenseDate} LIKE ?',
      whereArgs: ['$yearMonth%'],
      orderBy: '${DatabaseConstants.colExpenseDate} DESC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    return _db.query(
      DatabaseConstants.tableExpenses,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    ).then((rows) => rows.isNotEmpty ? rows.first : null);
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableExpenses,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableExpenses,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableExpenses,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<double> getTotalByProjectId(String projectId) async {
    final result = await _db.rawQuery(
      'SELECT SUM(${DatabaseConstants.colAmount}) AS total FROM ${DatabaseConstants.tableExpenses} WHERE ${DatabaseConstants.colProjectId} = ?',
      [projectId],
    );
    return (result.first['total'] as double?) ?? 0.0;
  }
}
