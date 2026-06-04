import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../models/progress_node.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/date_utils.dart' as du;
import '../../widgets/progress_bar.dart';
import '../../widgets/common/empty_state.dart';

class ProgressPage extends ConsumerWidget {
  final String projectId;

  const ProgressPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodesAsync = ref.watch(progressViewModelProvider(projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('工程进度'),
      ),
      body: nodesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: EmptyState(
            icon: Icons.error_outline,
            title: '加载失败',
            subtitle: error.toString(),
            actionLabel: '重试',
            onAction: () => ref
                .read(progressViewModelProvider(projectId).notifier)
                .loadNodes(projectId),
          ),
        ),
        data: (nodes) {
          if (nodes.isEmpty) {
            return const EmptyState(
              icon: Icons.timeline_outlined,
              title: '暂无进度数据',
              subtitle: '进度节点尚未初始化',
            );
          }

          final completedCount =
              nodes.where((n) => n.completedAt != null).length;
          final overallProgress =
              nodes.isNotEmpty ? completedCount / nodes.length : 0.0;

          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: ProgressBar(
                  progress: overallProgress,
                  label: '整体进度 ($completedCount/${nodes.length})',
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: nodes.length,
                  itemBuilder: (context, index) {
                    final node = nodes[index];
                    return _ProgressNodeTile(
                      key: ValueKey(node.id),
                      node: node,
                      projectId: projectId,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressNodeTile extends ConsumerWidget {
  final ProgressNode node;
  final String projectId;

  const _ProgressNodeTile({
    super.key,
    required this.node,
    required this.projectId,
  });

  String _nodeTypeLabel(String nodeType) {
    try {
      return ProgressNodeType.values
          .firstWhere((t) => t.name == nodeType)
          .label;
    } catch (_) {
      return nodeType;
    }
  }

  IconData _statusIcon() {
    if (node.completedAt != null) return Icons.check_circle;
    if (node.startedAt != null) return Icons.sync;
    return Icons.schedule;
  }

  Color _statusColor() {
    if (node.completedAt != null) return Colors.green;
    if (node.startedAt != null) return Colors.orange;
    return Colors.grey;
  }

  String _statusText() {
    if (node.completedAt != null) return '已完成';
    if (node.startedAt != null) return '进行中';
    return '待开始';
  }

  String _dateText(String? iso) {
    if (iso == null || iso.isEmpty) return '--';
    return du.AppDateUtils.format(iso);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = _statusColor();
    final label = _nodeTypeLabel(node.nodeType);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: ListTile(
        leading: Icon(_statusIcon(), color: color, size: 28),
        title: Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          node.completedAt != null
              ? '完成于 ${_dateText(node.completedAt)}'
              : node.startedAt != null
                  ? '开始于 ${_dateText(node.startedAt)}'
                  : '未开始',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.disabledColor,
          ),
        ),
        trailing: node.completedAt != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _statusText(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'reset') {
                        final notifier = ref
                            .read(progressViewModelProvider(projectId).notifier);
                        await notifier.updateNode(
                          node.copyWith(
                            nodeType: node.nodeType,
                            startedAt: null,
                            completedAt: null,
                            updatedAt: du.AppDateUtils.now(),
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'reset',
                        child: Row(
                          children: [
                            Icon(Icons.undo, size: 18, color: Colors.grey),
                            SizedBox(width: 8),
                            Text('重置'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : PopupMenuButton<String>(
                onSelected: (action) async {
                  final notifier = ref
                      .read(progressViewModelProvider(projectId).notifier);
                  final now = du.AppDateUtils.now();
                  if (action == 'start') {
                    await notifier.updateNode(
                      node.copyWith(
                        nodeType: node.nodeType,
                        startedAt: now,
                        updatedAt: now,
                      ),
                    );
                  } else if (action == 'complete') {
                    await notifier.updateNode(
                      node.copyWith(
                        nodeType: node.nodeType,
                        completedAt: now,
                        startedAt: node.startedAt ?? now,
                        updatedAt: now,
                      ),
                    );
                  }
                },
                itemBuilder: (context) => [
                  if (node.startedAt == null)
                    const PopupMenuItem(
                      value: 'start',
                      child: ListTile(
                        leading: Icon(Icons.play_arrow, color: Colors.orange),
                        title: Text('开始施工'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'complete',
                    child: ListTile(
                      leading: Icon(Icons.check, color: Colors.green),
                      title: Text('标记完成'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: color == Colors.grey
                            ? Colors.grey.shade300
                            : color,
                        width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _statusText(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.arrow_drop_down,
                          size: 16, color: color),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
