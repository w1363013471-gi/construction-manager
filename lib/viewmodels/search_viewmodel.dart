import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/project.dart';
import '../../models/worker.dart';
import '../../models/material_order.dart';
import '../../data/repository/project_repository.dart';
import '../../data/repository/worker_repository.dart';
import '../../data/repository/material_repository.dart';
import 'providers/repository_providers.dart';

class SearchResults {
  final List<Project> projects;
  final List<Worker> workers;
  final List<MaterialOrder> materials;

  const SearchResults({
    required this.projects,
    required this.workers,
    required this.materials,
  });

  bool get isEmpty =>
      projects.isEmpty && workers.isEmpty && materials.isEmpty;

  factory SearchResults.empty() => const SearchResults(
        projects: [],
        workers: [],
        materials: [],
      );
}

class SearchViewModel extends StateNotifier<AsyncValue<SearchResults>> {
  final ProjectRepository _projectRepository;
  final WorkerRepository _workerRepository;
  final MaterialRepository _materialRepository;

  SearchViewModel(
    this._projectRepository,
    this._workerRepository,
    this._materialRepository,
  ) : super(const AsyncValue.data(SearchResults(
          projects: [],
          workers: [],
          materials: [],
        )));

  Future<void> search(String query) async {
    if (query.isEmpty) {
      state = const AsyncValue.data(SearchResults(
        projects: [],
        workers: [],
        materials: [],
      ));
      return;
    }

    state = const AsyncValue.loading();
    try {
      final allProjects = await _projectRepository.getAll();
      final allWorkers = await _workerRepository.getAll();
      final allMaterials = await _materialRepository.getAll();

      final lowerQuery = query.toLowerCase();
      final projects = allProjects
          .where((p) => p.name.toLowerCase().contains(lowerQuery))
          .toList();
      final workers = allWorkers
          .where((w) => w.name.toLowerCase().contains(lowerQuery))
          .toList();
      final materials = allMaterials
          .where((m) => m.name.toLowerCase().contains(lowerQuery))
          .toList();

      state = AsyncValue.data(SearchResults(
        projects: projects,
        workers: workers,
        materials: materials,
      ));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final searchViewModelProvider =
    StateNotifierProvider<SearchViewModel, AsyncValue<SearchResults>>(
  (ref) {
    final projectRepository = ref.watch(projectRepositoryProvider);
    final workerRepository = ref.watch(workerRepositoryProvider);
    final materialRepository = ref.watch(materialRepositoryProvider);
    return SearchViewModel(
        projectRepository, workerRepository, materialRepository);
  },
);
