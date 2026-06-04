import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository/project_repository.dart';
import '../../data/repository/worker_repository.dart';
import '../../data/repository/work_report_repository.dart';
import '../../data/repository/expense_repository.dart';
import 'providers/repository_providers.dart';

class ProfileStats {
  final int projectCount;
  final int workerCount;
  final int reportCount;
  final double totalExpenses;

  const ProfileStats({
    required this.projectCount,
    required this.workerCount,
    required this.reportCount,
    required this.totalExpenses,
  });

  factory ProfileStats.empty() => const ProfileStats(
        projectCount: 0,
        workerCount: 0,
        reportCount: 0,
        totalExpenses: 0,
      );
}

class ProfileViewModel extends StateNotifier<AsyncValue<ProfileStats>> {
  final ProjectRepository _projectRepository;
  final WorkerRepository _workerRepository;
  final WorkReportRepository _workReportRepository;
  final ExpenseRepository _expenseRepository;

  ProfileViewModel(
    this._projectRepository,
    this._workerRepository,
    this._workReportRepository,
    this._expenseRepository,
  ) : super(const AsyncValue.loading()) {
    loadStats();
  }

  Future<void> loadStats() async {
    state = const AsyncValue.loading();
    try {
      final projects = await _projectRepository.getAll();
      final workers = await _workerRepository.getAll();
      final reports = await _workReportRepository.getAll();
      final expenses = await _expenseRepository.getAll();

      final totalExpenses =
          expenses.fold<double>(0, (sum, e) => sum + e.amount);

      state = AsyncValue.data(ProfileStats(
        projectCount: projects.length,
        workerCount: workers.length,
        reportCount: reports.length,
        totalExpenses: totalExpenses,
      ));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final profileViewModelProvider =
    StateNotifierProvider<ProfileViewModel, AsyncValue<ProfileStats>>(
  (ref) {
    final projectRepository = ref.watch(projectRepositoryProvider);
    final workerRepository = ref.watch(workerRepositoryProvider);
    final workReportRepository = ref.watch(workReportRepositoryProvider);
    final expenseRepository = ref.watch(expenseRepositoryProvider);
    return ProfileViewModel(projectRepository, workerRepository,
        workReportRepository, expenseRepository);
  },
);
