import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/toilet_distance.dart';
import '../../data/repository/toilet_repository.dart';
import 'providers/repository_providers.dart';

class ToiletDistanceViewModel
    extends StateNotifier<AsyncValue<List<ToiletDistance>>> {
  final ToiletRepository _toiletRepository;

  ToiletDistanceViewModel(this._toiletRepository, String projectId)
      : super(const AsyncValue.loading()) {
    loadDistances();
  }

  Future<void> loadDistances() async {
    state = const AsyncValue.loading();
    try {
      final distances = await _toiletRepository.getAll();
      state = AsyncValue.data(distances);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addDistance(ToiletDistance distance) async {
    try {
      await _toiletRepository.insert(distance);
      loadDistances();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateDistance(ToiletDistance distance) async {
    try {
      await _toiletRepository.update(distance);
      loadDistances();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteDistance(String id) async {
    try {
      await _toiletRepository.delete(id);
      loadDistances();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final toiletDistanceViewModelProvider = StateNotifierProvider.family<
    ToiletDistanceViewModel, AsyncValue<List<ToiletDistance>>, String>(
  (ref, projectId) {
    final toiletRepository = ref.watch(toiletRepositoryProvider);
    return ToiletDistanceViewModel(toiletRepository, projectId);
  },
);
