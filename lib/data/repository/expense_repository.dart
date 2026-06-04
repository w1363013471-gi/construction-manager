import '../../models/expense.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart';
import '../dao/expense_dao.dart';

class ExpenseRepository {
  final ExpenseDao dao;

  ExpenseRepository({required this.dao});

  Future<List<Expense>> getByProjectId(String projectId) async {
    final rows = await dao.getByProjectId(projectId);
    return rows.map((m) => Expense.fromMap(m)).toList();
  }

  Future<List<Expense>> getAll() async {
    final rows = await dao.getAll();
    return rows.map((m) => Expense.fromMap(m)).toList();
  }

  Future<List<Expense>> getByCategory(String category) async {
    final rows = await dao.getByCategory(category);
    return rows.map((m) => Expense.fromMap(m)).toList();
  }

  Future<List<Expense>> getByDateRange(String start, String end) async {
    final rows = await dao.getByDateRange(start, end);
    return rows.map((m) => Expense.fromMap(m)).toList();
  }

  Future<List<Expense>> getByMonth(String yearMonth) async {
    final rows = await dao.getByMonth(yearMonth);
    return rows.map((m) => Expense.fromMap(m)).toList();
  }

  Future<Expense?> getById(String id) async {
    final row = await dao.getById(id);
    if (row == null) return null;
    return Expense.fromMap(row);
  }

  Future<Expense> insert(Expense expense) async {
    final now = AppDateUtils.now();
    final id = expense.id.isEmpty ? UuidUtils.generate() : expense.id;
    final row = expense.copyWith(
      id: id,
      createdAt: now,
    ).toMap();
    await dao.insert(row);
    return Expense.fromMap(row);
  }

  Future<Expense> update(Expense expense) async {
    final row = expense.toMap();
    await dao.update(row);
    return Expense.fromMap(row);
  }

  Future<void> delete(String id) async {
    await dao.delete(id);
  }

  Future<double> getTotalByProjectId(String projectId) async {
    return dao.getTotalByProjectId(projectId);
  }
}
