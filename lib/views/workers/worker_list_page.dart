import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/worker.dart';
import '../../core/constants/app_enums.dart';
import '../../viewmodels/worker_list_viewmodel.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class WorkerListPage extends ConsumerWidget {
  final String? projectId;

  const WorkerListPage({super.key, this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workersAsync = ref.watch(workerListViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('工人管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '添加工人',
            onPressed: () => context.push('/workers/add'),
          ),
        ],
      ),
      body: workersAsync.when(
        loading: () => const LoadingIndicator(message: '加载中...'),
        error: (error, _) => Center(
          child: EmptyState(
            icon: Icons.error_outline,
            title: '加载失败',
            subtitle: error.toString(),
            actionLabel: '重试',
            onAction: () =>
                ref.read(workerListViewModelProvider.notifier).loadWorkers(),
          ),
        ),
        data: (workers) {
          if (workers.isEmpty) {
            return EmptyState(
              icon: Icons.people_outline,
              title: '暂无工人',
              subtitle: '点击右上角添加工人',
              actionLabel: '添加工人',
              onAction: () => context.push('/workers/add'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 88),
            itemCount: workers.length,
            itemBuilder: (context, index) {
              final worker = workers[index];
              return _WorkerCard(
                worker: worker,
                onEdit: () => context.push('/workers/${worker.id}/edit'),
                onDelete: () => _confirmDelete(context, ref, worker),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/workers/add'),
        tooltip: '添加工人',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Worker worker) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除工人「${worker.name}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              ref.read(workerListViewModelProvider.notifier).deleteWorker(worker.id);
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

class _WorkerCard extends StatelessWidget {
  final Worker worker;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _WorkerCard({
    required this.worker,
    required this.onEdit,
    required this.onDelete,
  });

  String _tradeLabel(String trade) {
    try {
      return Trade.values.firstWhere((t) => t.name == trade).label;
    } catch (_) {
      return trade;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tradeLabel = _tradeLabel(worker.trade);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              child: Text(
                worker.name.isNotEmpty ? worker.name[0] : '?',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        worker.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tradeLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (worker.phone != null)
                    Row(
                      children: [
                        Icon(Icons.phone_outlined,
                            size: 14, color: theme.textTheme.bodySmall?.color),
                        const SizedBox(width: 4),
                        Text(
                          worker.phone!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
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
          ],
        ),
      ),
    );
  }
}
