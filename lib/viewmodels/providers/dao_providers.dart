import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../data/dao/project_dao.dart';
import '../../data/dao/worker_dao.dart';
import '../../data/dao/work_report_dao.dart';
import '../../data/dao/progress_node_dao.dart';
import '../../data/dao/toilet_distance_dao.dart';
import '../../data/dao/material_order_dao.dart';
import '../../data/dao/bathroom_fixture_dao.dart';
import '../../data/dao/photo_dao.dart';
import '../../data/dao/expense_dao.dart';
import '../../data/dao/todo_dao.dart';
import 'database_provider.dart';

final projectDaoProvider = Provider<ProjectDao>((ref) {
  final db = ref.watch(databaseProvider);
  return ProjectDao(db);
});

final workerDaoProvider = Provider<WorkerDao>((ref) {
  final db = ref.watch(databaseProvider);
  return WorkerDao(db);
});

final workReportDaoProvider = Provider<WorkReportDao>((ref) {
  final db = ref.watch(databaseProvider);
  return WorkReportDao(db);
});

final progressNodeDaoProvider = Provider<ProgressNodeDao>((ref) {
  final db = ref.watch(databaseProvider);
  return ProgressNodeDao(db);
});

final toiletDistanceDaoProvider = Provider<ToiletDistanceDao>((ref) {
  final db = ref.watch(databaseProvider);
  return ToiletDistanceDao(db);
});

final materialOrderDaoProvider = Provider<MaterialOrderDao>((ref) {
  final db = ref.watch(databaseProvider);
  return MaterialOrderDao(db);
});

final bathroomFixtureDaoProvider = Provider<BathroomFixtureDao>((ref) {
  final db = ref.watch(databaseProvider);
  return BathroomFixtureDao(db);
});

final photoDaoProvider = Provider<PhotoDao>((ref) {
  final db = ref.watch(databaseProvider);
  return PhotoDao(db);
});

final expenseDaoProvider = Provider<ExpenseDao>((ref) {
  final db = ref.watch(databaseProvider);
  return ExpenseDao(db);
});

final todoDaoProvider = Provider<TodoDao>((ref) {
  final db = ref.watch(databaseProvider);
  return TodoDao(db);
});
