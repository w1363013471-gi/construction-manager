import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/project.dart';
import '../../data/repository/project_repository.dart';
import 'providers/repository_providers.dart';

class ProjectDetailViewModel extends StateNotifier<AsyncValue<Project?>> {
  final ProjectRepository _projectRepository;

  ProjectDetailViewModel(this._projectRepository, String projectId)
      : super(const AsyncValue.loading()) {
    loadProject(projectId);
  }

  Future<void> loadProject(String id) async {
    state = const AsyncValue.loading();
    try {
      final project = await _projectRepository.getById(id);
      state = AsyncValue.data(project);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteProject() async {
    final current = state.valueOrNull;
    if (current == null) return;
    try {
      await _projectRepository.delete(current.id);
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final projectDetailViewModelProvider = StateNotifierProvider.family<
    ProjectDetailViewModel, AsyncValue<Project?>, String>(
  (ref, projectId) {
    final projectRepository = ref.watch(projectRepositoryProvider);
    return ProjectDetailViewModel(projectRepository, projectId);
  },
);
