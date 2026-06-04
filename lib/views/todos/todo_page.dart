import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/todo_item.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class TodoPage extends ConsumerWidget {
  final String? projectId;

  const TodoPage({super.key, this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todoViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('待办事项'),
      ),
      body: todosAsync.when(
        loading: () => const LoadingIndicator(message: '加载中...'),
        error: (error, _) => Center(
          child: EmptyState(
            icon: Icons.error_outline,
            title: '加载失败',
            subtitle: error.toString(),
            actionLabel: '重试',
            onAction: () =>
                ref.read(todoViewModelProvider.notifier).loadTodos(),
          ),
        ),
        data: (todos) {
          final incomplete =
              todos.where((t) => !t.isCompleted).toList();
          final completed =
              todos.where((t) => t.isCompleted).toList();

          if (todos.isEmpty) {
            return EmptyState(
              icon: Icons.checklist_outlined,
              title: '暂无待办事项',
              subtitle: '点击右下角添加待办',
              actionLabel: '新增待办',
              onAction: () => context.push('/todos/add'),
            );
          }

          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              if (incomplete.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    '未完成',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                ...incomplete.map((todo) => _TodoItem(
                      todo: todo,
                      onToggle: () => ref
                          .read(todoViewModelProvider.notifier)
                          .toggleComplete(todo),
                      onDelete: () => _confirmDelete(context, ref, todo),
                    )),
              ],
              if (completed.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    '已完成',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                ...completed.map((todo) => _TodoItem(
                      todo: todo,
                      onToggle: () => ref
                          .read(todoViewModelProvider.notifier)
                          .toggleComplete(todo),
                      onDelete: () => _confirmDelete(context, ref, todo),
                      isCompleted: true,
                    )),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/todos/add'),
        tooltip: '新增待办',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, TodoItem todo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除待办'),
        content: Text('确认删除「${todo.title}」？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              ref.read(todoViewModelProvider.notifier).deleteTodo(todo.id);
              Navigator.pop(ctx);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _TodoItem extends StatelessWidget {
  final TodoItem todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final bool isCompleted;

  const _TodoItem({
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    this.isCompleted = false,
  });

  String _formatDueDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = dt.difference(today).inDays;
    if (diff < 0) return '${-diff}天前';
    if (diff == 0) return '今天';
    return '$diff天后';
  }

  Color _priorityColor(int priority) {
    switch (priority) {
      case 2:
        return Colors.red;
      case 1:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _priorityLabel(int priority) {
    switch (priority) {
      case 2:
        return '高';
      case 1:
        return '中';
      default:
        return '低';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueText = _formatDueDate(todo.dueDate);
    final isOverdue = todo.dueDate != null &&
        DateTime.tryParse(todo.dueDate!) != null &&
        DateTime.tryParse(todo.dueDate!)!.isBefore(DateTime.now()) &&
        !todo.isCompleted;

    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  todo.isCompleted
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: todo.isCompleted
                      ? Colors.green
                      : theme.textTheme.bodySmall?.color,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: todo.isCompleted
                              ? theme.disabledColor
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (todo.priority >= 2)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: _priorityColor(todo.priority).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _priorityLabel(todo.priority),
                      style: TextStyle(
                        color: _priorityColor(todo.priority),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (dueText.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? Colors.red.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      dueText,
                      style: TextStyle(
                        color: isOverdue ? Colors.red : Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
