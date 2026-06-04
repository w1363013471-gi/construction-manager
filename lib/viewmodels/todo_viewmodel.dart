import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/todo_item.dart';
import '../data/repository/todo_repository.dart';
import 'providers/repository_providers.dart';

class TodoViewModel extends StateNotifier<AsyncValue<List<TodoItem>>> {
  final TodoRepository _todoRepository;

  TodoViewModel(this._todoRepository) : super(const AsyncValue.loading()) {
    loadTodos();
  }

  Future<void> loadTodos() async {
    state = const AsyncValue.loading();
    try {
      final todos = await _todoRepository.getAll();
      state = AsyncValue.data(todos);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> toggleComplete(TodoItem todo) async {
    try {
      final newValue = !todo.isCompleted;
      await _todoRepository.toggleComplete(todo.id, newValue);
      final current = state.valueOrNull ?? [];
      final updated = current
          .map((t) => t.id == todo.id ? t.copyWith(isCompleted: newValue) : t)
          .toList();
      state = AsyncValue.data(updated);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addTodo(TodoItem todo) async {
    try {
      await _todoRepository.insert(todo);
      await loadTodos();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteTodo(String id) async {
    try {
      await _todoRepository.delete(id);
      final current = state.valueOrNull ?? [];
      state = AsyncValue.data(current.where((t) => t.id != id).toList());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  List<TodoItem> getIncompleteTodos() {
    return state.when(
      data: (todos) =>
          todos.where((t) => !t.isCompleted).toList(),
      loading: () => [],
      error: (_, __) => [],
    );
  }
}

final todoViewModelProvider =
    StateNotifierProvider<TodoViewModel, AsyncValue<List<TodoItem>>>(
  (ref) {
    final todoRepository = ref.watch(todoRepositoryProvider);
    return TodoViewModel(todoRepository);
  },
);
