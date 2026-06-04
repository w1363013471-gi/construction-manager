import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/expense.dart';
import '../../data/repository/expense_repository.dart';
import 'providers/repository_providers.dart';

class ExpenseViewModel extends StateNotifier<AsyncValue<List<Expense>>> {
  final ExpenseRepository _expenseRepository;
  final String? _projectId;

  ExpenseViewModel(this._expenseRepository, {String? projectId})
      : _projectId = projectId,
        super(const AsyncValue.loading()) {
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    state = const AsyncValue.loading();
    try {
      List<Expense> expenses;
      if (_projectId != null) {
        expenses = await _expenseRepository.getByProject(_projectId!);
      } else {
        expenses = await _expenseRepository.getAll();
      }
      state = AsyncValue.data(expenses);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addExpense(Expense expense) async {
    try {
      await _expenseRepository.insert(expense);
      loadExpenses();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  double getTotal() {
    return state.when(
      data: (expenses) =>
          expenses.fold<double>(0, (sum, e) => sum + e.amount),
      loading: () => 0,
      error: (_, __) => 0,
    );
  }
}

final expenseViewModelProvider =
    StateNotifierProvider<ExpenseViewModel, AsyncValue<List<Expense>>>(
  (ref) {
    final expenseRepository = ref.watch(expenseRepositoryProvider);
    return ExpenseViewModel(expenseRepository);
  },
);
