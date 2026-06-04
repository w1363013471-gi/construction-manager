import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/project.dart';
import '../../data/repository/project_repository.dart';
import 'providers/repository_providers.dart';

class ProjectListViewModel
    extends StateNotifier<AsyncValue<List<Project>>> {
  final ProjectRepository _projectRepository;
  String? _statusFilter;

  ProjectListViewModel(this._projectRepository)
      : _statusFilter = null,
        super(const AsyncValue.loading()) {
    loadProjects();
  }

  Future<void> loadProjects() async {
    state = const AsyncValue.loading();
    try {
      List<Project> projects;
      if (_statusFilter != null) {
        projects = await _projectRepository.getByStatus(_statusFilter!);
      } else {
        projects = await _projectRepository.getAll();
      }
      state = AsyncValue.data(projects);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void filterByStatus(String? status) {
    _statusFilter = status;
    loadProjects();
  }

  void search(String query) {
    final currentState = state;
    currentState.whenData((projects) {
      if (query.isEmpty) {
        loadProjects();
      } else {
        final filtered = projects
            .where((p) =>
                p.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        state = AsyncValue.data(filtered);
      }
    });
  }

  Future<void> deleteProject(String id) async {
    try {
      await _projectRepository.delete(id);
      loadProjects();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final projectListViewModelProvider = StateNotifierProvider<
    ProjectListViewModel, AsyncValue<List<Project>>>(
  (ref) {
    final projectRepository = ref.watch(projectRepositoryProvider);
    return ProjectListViewModel(projectRepository);
  },
);
