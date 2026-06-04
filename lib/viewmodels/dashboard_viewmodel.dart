import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/project.dart';
import '../../data/repository/project_repository.dart';
import 'providers/repository_providers.dart';

class DashboardStats {
  final int activeProjects;
  final int completedProjects;
  final double overallProgress;

  const DashboardStats({
    required this.activeProjects,
    required this.completedProjects,
    required this.overallProgress,
  });

  factory DashboardStats.fromProjects(List<Project> projects) {
    final activeProjects =
        projects.where((p) => p.status == 'inProgress').length;
    final completedProjects =
        projects.where((p) => p.status == 'completed').length;
    final overallProgress = 0.0; // TODO: compute from progress_nodes when available
    return DashboardStats(
      activeProjects: activeProjects,
      completedProjects: completedProjects,
      overallProgress: overallProgress,
    );
  }

  factory DashboardStats.empty() => const DashboardStats(
        activeProjects: 0,
        completedProjects: 0,
        overallProgress: 0,
      );
}

class DashboardViewModel
    extends StateNotifier<AsyncValue<List<Project>>> {
  final ProjectRepository _projectRepository;

  DashboardViewModel(this._projectRepository)
      : super(const AsyncValue.loading()) {
    loadProjects();
  }

  Future<void> loadProjects() async {
    state = const AsyncValue.loading();
    try {
      final projects = await _projectRepository.getAll();
      state = AsyncValue.data(projects);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final dashboardViewModelProvider =
    StateNotifierProvider<DashboardViewModel, AsyncValue<List<Project>>>(
  (ref) {
    final projectRepository = ref.watch(projectRepositoryProvider);
    return DashboardViewModel(projectRepository);
  },
);

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final projectsAsync = ref.watch(dashboardViewModelProvider);
  return projectsAsync.when(
    data: (projects) => DashboardStats.fromProjects(projects),
    loading: () => DashboardStats.empty(),
    error: (_, __) => DashboardStats.empty(),
  );
});
