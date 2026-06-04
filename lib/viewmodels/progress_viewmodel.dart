import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/progress_node.dart';
import '../../data/repository/progress_repository.dart';
import 'providers/repository_providers.dart';

class ProgressViewModel
    extends StateNotifier<AsyncValue<List<ProgressNode>>> {
  final ProgressRepository _progressRepository;
  final String _projectId;

  ProgressViewModel(this._progressRepository, String projectId)
      : _projectId = projectId,
        super(const AsyncValue.loading()) {
    loadNodes(projectId);
  }

  Future<void> loadNodes(String projectId) async {
    state = const AsyncValue.loading();
    try {
      final nodes = await _progressRepository.getByProjectId(projectId);
      state = AsyncValue.data(nodes);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateNode(ProgressNode node) async {
    try {
      await _progressRepository.update(node);
      // Reload all nodes from DB to ensure state integrity
      final fresh = await _progressRepository.getByProjectId(_projectId);
      state = AsyncValue.data(fresh);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final progressViewModelProvider = StateNotifierProvider.family<
    ProgressViewModel, AsyncValue<List<ProgressNode>>, String>(
  (ref, projectId) {
    final progressRepository = ref.watch(progressRepositoryProvider);
    return ProgressViewModel(progressRepository, projectId);
  },
);
