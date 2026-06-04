import '../../models/todo_item.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/todo_dao.dart';

class TodoRepository {
  final TodoDao dao;

  TodoRepository({required this.dao});

  Future<List<TodoItem>> getAll() async {
    final rows = await dao.getAll();
    return rows.map((m) => TodoItem.fromMap(m)).toList();
  }

  Future<TodoItem?> getById(String id) async {
    final row = await dao.getById(id);
    if (row == null) return null;
    return TodoItem.fromMap(row);
  }

  Future<List<TodoItem>> getByProjectId(String projectId) async {
    final rows = await dao.getByProjectId(projectId);
    return rows.map((m) => TodoItem.fromMap(m)).toList();
  }

  Future<List<TodoItem>> getIncomplete() async {
    final rows = await dao.getIncomplete();
    return rows.map((m) => TodoItem.fromMap(m)).toList();
  }

  Future<List<TodoItem>> getTodayTasks(String todayDate) async {
    final rows = await dao.getTodayTasks(todayDate);
    return rows.map((m) => TodoItem.fromMap(m)).toList();
  }

  Future<TodoItem> insert(TodoItem item) async {
    final now = AppDateUtils.now();
    final id = item.id.isEmpty ? UuidUtils.generate() : item.id;
    final row = item.copyWith(
      id: id,
      createdAt: now,
      updatedAt: now,
    ).toMap();
    await dao.insert(row);
    return TodoItem.fromMap(row);
  }

  Future<TodoItem> update(TodoItem item) async {
    final now = AppDateUtils.now();
    final row = item.copyWith(updatedAt: now).toMap();
    await dao.update(row);
    return TodoItem.fromMap(row);
  }

  Future<void> delete(String id) async {
    await dao.delete(id);
  }

  Future<void> toggleComplete(String id, bool isCompleted) async {
    await dao.toggleComplete(id, isCompleted);
  }
}
