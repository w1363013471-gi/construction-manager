import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/material_order.dart';
import '../../data/repository/material_repository.dart';
import 'providers/repository_providers.dart';

class MaterialOrderListViewModel
    extends StateNotifier<AsyncValue<List<MaterialOrder>>> {
  final MaterialRepository _materialRepository;

  MaterialOrderListViewModel(this._materialRepository)
      : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _materialRepository.getAll();
      state = AsyncValue.data(orders);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void filterByCategory(String? category) {
    final currentState = state;
    currentState.whenData((orders) {
      if (category == null) {
        loadOrders();
      } else {
        final filtered = orders
            .where((o) => o.category == category)
            .toList();
        state = AsyncValue.data(filtered);
      }
    });
  }

  void filterByStatus(String? status) {
    final currentState = state;
    currentState.whenData((orders) {
      if (status == null) {
        loadOrders();
      } else {
        final filtered = orders
            .where((o) => o.status == status)
            .toList();
        state = AsyncValue.data(filtered);
      }
    });
  }

  void search(String query) {
    final currentState = state;
    currentState.whenData((orders) {
      if (query.isEmpty) {
        loadOrders();
      } else {
        final filtered = orders
            .where((o) =>
                o.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        state = AsyncValue.data(filtered);
      }
    });
  }
}

final materialOrderListViewModelProvider =
    StateNotifierProvider<MaterialOrderListViewModel,
        AsyncValue<List<MaterialOrder>>>(
  (ref) {
    final materialRepository = ref.watch(materialRepositoryProvider);
    return MaterialOrderListViewModel(materialRepository);
  },
);
