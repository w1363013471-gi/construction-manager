import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/photo.dart';
import '../../data/repository/photo_repository.dart';
import 'providers/repository_providers.dart';

class PhotoViewModel extends StateNotifier<AsyncValue<List<Photo>>> {
  final PhotoRepository _photoRepository;

  PhotoViewModel(this._photoRepository, String projectId)
      : super(const AsyncValue.loading()) {
    loadPhotos();
  }

  Future<void> loadPhotos() async {
    state = const AsyncValue.loading();
    try {
      final photos = await _photoRepository.getAll();
      state = AsyncValue.data(photos);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void filterByCategory(String? category) {
    final currentState = state;
    currentState.whenData((photos) {
      if (category == null) {
        loadPhotos();
      } else {
        final filtered = photos
            .where((p) => p.category == category)
            .toList();
        state = AsyncValue.data(filtered);
      }
    });
  }

  Future<void> addPhoto(Photo photo) async {
    try {
      await _photoRepository.insert(photo);
      loadPhotos();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deletePhoto(String id) async {
    try {
      await _photoRepository.delete(id);
      loadPhotos();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final photoViewModelProvider = StateNotifierProvider.family<
    PhotoViewModel, AsyncValue<List<Photo>>, String>(
  (ref, projectId) {
    final photoRepository = ref.watch(photoRepositoryProvider);
    return PhotoViewModel(photoRepository, projectId);
  },
);
