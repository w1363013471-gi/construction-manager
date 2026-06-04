import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/project_list_viewmodel.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../models/todo_item.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/project_card.dart';
import '../../core/constants/app_strings.dart';
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectListViewModelProvider);
    final todosAsync = ref.watch(todoViewModelProvider);
    final stats = ref.watch(dashboardStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 统计概览卡片 ──
            _StatsOverview(stats: stats, todosAsync: todosAsync),
            const SizedBox(height: 20),

            // ── 待办事项 section ──
            _SectionHeader(
              icon: Icons.checklist_rtl_outlined,
              title: AppStrings.todayTodos,
              color: Colors.orange,
              onViewAll: () => context.push('/todos'),
            ),
            const SizedBox(height: 8),
            _TodoList(todosAsync: todosAsync, ref: ref),
            const SizedBox(height: 24),

            // ── 工地列表 section ──
            _SectionHeader(
              icon: Icons.construction_outlined,
              title: '工地列表',
              color: Colors.blue,
              onViewAll: () => context.push('/projects'),
            ),
            const SizedBox(height: 8),
            _ProjectList(projectsAsync: projectsAsync),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/projects/add'),
        tooltip: '新增工地',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ── 统计概览卡片 ──
class _StatsOverview extends StatelessWidget {
  final DashboardStats stats;
  final AsyncValue<List<TodoItem>> todosAsync;

  const _StatsOverview({required this.stats, required this.todosAsync});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendingTodos = todosAsync.when(
      data: (todos) => todos.where((t) => !t.isCompleted).length,
      loading: () => 0,
      error: (_, __) => 0,
    );

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Row(
          children: [
            _StatItem(
              icon: Icons.construction,
              iconColor: Colors.blue,
              count: stats.activeProjects + stats.completedProjects,
              label: '全部工地',
            ),
            _Divider(),
            _StatItem(
              icon: Icons.engineering,
              iconColor: Colors.orange,
              count: stats.activeProjects,
              label: '施工中',
            ),
            _Divider(),
            _StatItem(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              count: stats.completedProjects,
              label: '已完工',
            ),
            _Divider(),
            _StatItem(
              icon: Icons.checklist_outlined,
              iconColor: Colors.red,
              count: pendingTodos,
              label: '待办',
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final int count;
  final String label;

  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.disabledColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: Theme.of(context).dividerColor.withOpacity(0.3),
    );
  }
}

// ── Section header ──
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onViewAll;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.color,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onViewAll,
          child: const Text(AppStrings.viewAll),
        ),
      ],
    );
  }
}

// ── Todo list ──
class _TodoList extends StatelessWidget {
  final AsyncValue<List<TodoItem>> todosAsync;
  final WidgetRef ref;

  const _TodoList({required this.todosAsync, required this.ref});

  @override
  Widget build(BuildContext context) {
    return todosAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: '加载失败',
        subtitle: error.toString(),
      ),
      data: (todos) {
        final incomplete = todos.where((t) => !t.isCompleted).toList();
        if (incomplete.isEmpty) {
          return const _SectionEmpty(
            icon: Icons.checklist_outlined,
            text: '暂无待办事项',
          );
        }
        final display = incomplete.take(5).toList();
        return Column(
          children: [
            ...display.map((todo) => _DashboardTodoTile(
                  todo: todo,
                  onToggle: () =>
                      ref.read(todoViewModelProvider.notifier).toggleComplete(todo),
                )),
            if (incomplete.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '还有 ${incomplete.length - 5} 条待办...',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).disabledColor,
                      ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DashboardTodoTile extends StatelessWidget {
  final TodoItem todo;
  final VoidCallback onToggle;

  const _DashboardTodoTile({required this.todo, required this.onToggle});

  String _dueText(String? iso) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueText = _dueText(todo.dueDate);
    final isOverdue = todo.dueDate != null &&
        DateTime.tryParse(todo.dueDate!) != null &&
        DateTime.tryParse(todo.dueDate!)!.isBefore(DateTime.now()) &&
        !todo.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.radio_button_unchecked,
                size: 20,
                color: theme.textTheme.bodySmall?.color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  todo.title,
                  style: theme.textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (todo.priority >= 2)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: _priorityColor(todo.priority).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '高',
                    style: TextStyle(
                      color: _priorityColor(todo.priority),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (dueText.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    );
  }
}

// ── Project list ──
class _ProjectList extends StatelessWidget {
  final AsyncValue projectsAsync;

  const _ProjectList({required this.projectsAsync});

  @override
  Widget build(BuildContext context) {
    return projectsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: '加载失败',
        subtitle: error.toString(),
      ),
      data: (projects) {
        final list = projects as List;
        if (list.isEmpty) {
          return const _SectionEmpty(
            icon: Icons.construction_outlined,
            text: '还没有工地项目',
          );
        }
        return Column(
          children: list
              .map((project) => ProjectCard(
                    project: project,
                    onTap: () => context.push('/projects/${project.id}'),
                  ))
              .toList(),
        );
      },
    );
  }
}

// ── Shared empty state widget ──
class _SectionEmpty extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SectionEmpty({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: theme.disabledColor),
          const SizedBox(height: 8),
          Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.disabledColor,
            ),
          ),
        ],
      ),
    );
  }
}
