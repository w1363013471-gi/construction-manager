import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/worker.dart';
import '../../data/repository/worker_repository.dart';
import 'providers/repository_providers.dart';

class WorkerListViewModel
    extends StateNotifier<AsyncValue<List<Worker>>> {
  final WorkerRepository _workerRepository;

  WorkerListViewModel(this._workerRepository)
      : super(const AsyncValue.loading()) {
    loadWorkers();
  }

  Future<void> loadWorkers() async {
    state = const AsyncValue.loading();
    try {
      final workers = await _workerRepository.getAll();
      state = AsyncValue.data(workers);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void search(String query) {
    final currentState = state;
    currentState.whenData((workers) {
      if (query.isEmpty) {
        loadWorkers();
      } else {
        final filtered = workers
            .where((w) =>
                w.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        state = AsyncValue.data(filtered);
      }
    });
  }

  Future<void> deleteWorker(String id) async {
    try {
      await _workerRepository.delete(id);
      loadWorkers();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final workerListViewModelProvider =
    StateNotifierProvider<WorkerListViewModel, AsyncValue<List<Worker>>>(
  (ref) {
    final workerRepository = ref.watch(workerRepositoryProvider);
    return WorkerListViewModel(workerRepository);
  },
);
