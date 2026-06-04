import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/material_order.dart';
import '../../data/repository/material_repository.dart';
import 'providers/repository_providers.dart';

class MaterialOrderFormViewModel extends StateNotifier<MaterialOrder> {
  final MaterialRepository _materialRepository;

  MaterialOrderFormViewModel(this._materialRepository)
      : super(MaterialOrder.empty());

  void updateField(String field, dynamic value) {
    final current = state;
    switch (field) {
      case 'name':
        state = current.copyWith(name: value);
        break;
      case 'category':
        state = current.copyWith(category: value);
        break;
      case 'quantity':
        state = current.copyWith(quantity: value);
        break;
      case 'unit':
        state = current.copyWith(unit: value);
        break;
      case 'status':
        state = current.copyWith(status: value);
        break;
      case 'projectId':
        state = current.copyWith(projectId: value);
        break;
      case 'price':
        state = current.copyWith(price: value);
        break;
    }
  }

  Future<void> save() async {
    try {
      if (state.id.isEmpty) {
        await _materialRepository.insert(state);
      } else {
        await _materialRepository.update(state);
      }
    } catch (error, stackTrace) {
      throw error;
    }
  }
}

final materialOrderFormViewModelProvider =
    StateNotifierProvider<MaterialOrderFormViewModel, MaterialOrder>(
  (ref) {
    final materialRepository = ref.watch(materialRepositoryProvider);
    return MaterialOrderFormViewModel(materialRepository);
  },
);
