import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/bathroom_fixture.dart';
import '../../data/repository/bathroom_repository.dart';
import 'providers/repository_providers.dart';

class BathroomFixtureViewModel
    extends StateNotifier<AsyncValue<List<BathroomFixture>>> {
  final BathroomRepository _bathroomRepository;

  BathroomFixtureViewModel(this._bathroomRepository, String projectId)
      : super(const AsyncValue.loading()) {
    loadFixtures();
  }

  Future<void> loadFixtures() async {
    state = const AsyncValue.loading();
    try {
      final fixtures = await _bathroomRepository.getAll();
      state = AsyncValue.data(fixtures);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addFixture(BathroomFixture fixture) async {
    try {
      await _bathroomRepository.insert(fixture);
      loadFixtures();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateFixture(BathroomFixture fixture) async {
    try {
      await _bathroomRepository.update(fixture);
      loadFixtures();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteFixture(String id) async {
    try {
      await _bathroomRepository.delete(id);
      loadFixtures();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final bathroomFixtureViewModelProvider = StateNotifierProvider.family<
    BathroomFixtureViewModel, AsyncValue<List<BathroomFixture>>, String>(
  (ref, projectId) {
    final bathroomRepository = ref.watch(bathroomRepositoryProvider);
    return BathroomFixtureViewModel(bathroomRepository, projectId);
  },
);
