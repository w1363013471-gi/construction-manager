import 'package:sqflite/sqflite.dart';
import '../database/database_constants.dart';

class TodoDao {
  final Database _db;

  TodoDao(this._db);

  Future<List<Map<String, dynamic>>> getAll() async {
    return _db.query(
      DatabaseConstants.tableTodos,
      orderBy: '${DatabaseConstants.colPriority} ASC, ${DatabaseConstants.colDueDate} ASC',
    );
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    return _db.query(
      DatabaseConstants.tableTodos,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    ).then((rows) => rows.isNotEmpty ? rows.first : null);
  }

  Future<List<Map<String, dynamic>>> getByProjectId(String projectId) async {
    return _db.query(
      DatabaseConstants.tableTodos,
      where: '${DatabaseConstants.colProjectId} = ?',
      whereArgs: [projectId],
      orderBy: '${DatabaseConstants.colPriority} ASC, ${DatabaseConstants.colDueDate} ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getIncomplete() async {
    return _db.query(
      DatabaseConstants.tableTodos,
      where: '${DatabaseConstants.colIsCompleted} = 0',
      orderBy: '${DatabaseConstants.colDueDate} ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getTodayTasks(String todayDateStr) async {
    return _db.query(
      DatabaseConstants.tableTodos,
      where: '${DatabaseConstants.colDueDate} = ? AND ${DatabaseConstants.colIsCompleted} = 0',
      whereArgs: [todayDateStr],
      orderBy: '${DatabaseConstants.colPriority} ASC',
    );
  }

  Future<void> insert(Map<String, dynamic> row) async {
    await _db.insert(
      DatabaseConstants.tableTodos,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(Map<String, dynamic> row) async {
    await _db.update(
      DatabaseConstants.tableTodos,
      row,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [row[DatabaseConstants.colId]],
    );
  }

  Future<void> delete(String id) async {
    await _db.delete(
      DatabaseConstants.tableTodos,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleComplete(String id, bool isCompleted) async {
    await _db.update(
      DatabaseConstants.tableTodos,
      {DatabaseConstants.colIsCompleted: isCompleted ? 1 : 0},
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
