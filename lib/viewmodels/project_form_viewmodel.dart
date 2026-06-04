import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/project.dart';
import '../../data/repository/project_repository.dart';
import 'providers/repository_providers.dart';

class ProjectFormViewModel extends StateNotifier<Project> {
  final ProjectRepository _projectRepository;

  ProjectFormViewModel(this._projectRepository, {Project? project})
      : super(project ?? Project.empty());

  void updateField(String field, dynamic value) {
    final current = state;
    switch (field) {
      case 'name':
        state = current.copyWith(name: value);
        break;
      case 'address':
        state = current.copyWith(address: value);
        break;
      case 'status':
        state = current.copyWith(status: value);
        break;
      case 'startDate':
        state = current.copyWith(startDate: value);
        break;
      case 'endDate':
        state = current.copyWith(endDate: value);
        break;
      case 'description':
        state = current.copyWith(description: value);
        break;
    }
  }

  Future<void> save() async {
    try {
      if (state.id.isEmpty) {
        await _projectRepository.insert(state);
      } else {
        await _projectRepository.update(state);
      }
    } catch (error, stackTrace) {
      throw error;
    }
  }
}

final projectFormViewModelProvider =
    StateNotifierProvider<ProjectFormViewModel, Project>(
  (ref) {
    final projectRepository = ref.watch(projectRepositoryProvider);
    return ProjectFormViewModel(projectRepository);
  },
);
