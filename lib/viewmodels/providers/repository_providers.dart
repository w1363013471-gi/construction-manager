import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository/project_repository.dart';
import '../../data/repository/worker_repository.dart';
import '../../data/repository/work_report_repository.dart';
import '../../data/repository/progress_repository.dart';
import '../../data/repository/toilet_repository.dart';
import '../../data/repository/material_repository.dart';
import '../../data/repository/bathroom_repository.dart';
import '../../data/repository/photo_repository.dart';
import '../../data/repository/expense_repository.dart';
import '../../data/repository/todo_repository.dart';
import 'dao_providers.dart';
import 'database_provider.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository(
    ref.watch(projectDaoProvider),
    ref.watch(progressNodeDaoProvider),
    ref.watch(databaseProvider),
  );
});

final workerRepositoryProvider = Provider<WorkerRepository>((ref) {
  return WorkerRepository(ref.watch(workerDaoProvider));
});

final workReportRepositoryProvider = Provider<WorkReportRepository>((ref) {
  return WorkReportRepository(ref.watch(workReportDaoProvider));
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository(ref.watch(progressNodeDaoProvider));
});

final toiletRepositoryProvider = Provider<ToiletRepository>((ref) {
  return ToiletRepository(ref.watch(toiletDistanceDaoProvider));
});

final materialRepositoryProvider = Provider<MaterialRepository>((ref) {
  return MaterialRepository(dao: ref.watch(materialOrderDaoProvider));
});

final bathroomRepositoryProvider = Provider<BathroomRepository>((ref) {
  return BathroomRepository(dao: ref.watch(bathroomFixtureDaoProvider));
});

final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  return PhotoRepository(dao: ref.watch(photoDaoProvider));
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(dao: ref.watch(expenseDaoProvider));
});

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  return TodoRepository(dao: ref.watch(todoDaoProvider));
});
