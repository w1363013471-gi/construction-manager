import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/project_list_viewmodel.dart';
import '../../widgets/project_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_enums.dart';

class ProjectListPage extends ConsumerWidget {
  const ProjectListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectListViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('工地管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/projects/add'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: AppStrings.all,
                    selected: true,
                    onTap: () => ref
                        .read(projectListViewModelProvider.notifier)
                        .filterByStatus(null),
                  ),
                  ...ProjectStatus.values.map(
                    (status) => _FilterChip(
                      label: status.label,
                      onTap: () => ref
                          .read(projectListViewModelProvider.notifier)
                          .filterByStatus(status.name),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Project list
          Expanded(
            child: projectsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: EmptyState(
                  icon: Icons.error_outline,
                  title: '加载失败',
                  subtitle: error.toString(),
                  actionLabel: AppStrings.retry,
                  onAction: () => ref
                      .read(projectListViewModelProvider.notifier)
                      .loadProjects(),
                ),
              ),
              data: (projects) {
                if (projects.isEmpty) {
                  return EmptyState(
                    icon: Icons.construction_outlined,
                    title: '暂无工地',
                    subtitle: '点击右下角按钮添加新工地',
                    actionLabel: AppStrings.add,
                    onAction: () => context.push('/projects/add'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 80),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    return ProjectCard(
                      project: project,
                      onTap: () =>
                          context.push('/projects/${project.id}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            context.push('/projects/${project.id}/edit');
                          } else if (value == 'delete') {
                            _confirmDelete(context, ref, project.id, project.communityName);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 8),
                                Text('编辑'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                SizedBox(width: 8),
                                Text('删除', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除工地「$name」吗？\n删除后相关数据也会被清除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              ref.read(projectListViewModelProvider.notifier).deleteProject(id);
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool selected;

  const _FilterChip({
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: theme.colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: selected
              ? theme.colorScheme.onPrimaryContainer
              : theme.colorScheme.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}
