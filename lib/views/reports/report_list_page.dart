import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/work_report.dart';
import '../../core/constants/app_enums.dart';
import '../../viewmodels/providers/repository_providers.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class ReportListPage extends ConsumerStatefulWidget {
  final String? projectId;

  const ReportListPage({super.key, this.projectId});

  @override
  ConsumerState<ReportListPage> createState() => _ReportListPageState();
}

class _ReportListPageState extends ConsumerState<ReportListPage> {
  List<WorkReport> _reports = [];
  Map<String, String> _projectNames = {};
  Map<String, String> _workerNames = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    try {
      final reportRepo = ref.read(workReportRepositoryProvider);
      final projectRepo = ref.read(projectRepositoryProvider);
      final workerRepo = ref.read(workerRepositoryProvider);

      // Load reports
      List<WorkReport> reports;
      if (widget.projectId != null) {
        reports = await reportRepo.getByProjectId(widget.projectId!);
      } else {
        reports = await reportRepo.getAll();
      }

      // Load projects and workers for name lookup
      final projects = await projectRepo.getAll();
      final workers = await workerRepo.getAll();

      final projMap = <String, String>{};
      for (final p in projects) {
        projMap[p.id] = p.name;
      }
      final workMap = <String, String>{};
      for (final w in workers) {
        workMap[w.id] = w.name;
      }

      // Sort by project name, then by date descending within same project
      reports.sort((a, b) {
        final nameA = projMap[a.projectId] ?? '';
        final nameB = projMap[b.projectId] ?? '';
        final cmp = nameA.compareTo(nameB);
        if (cmp != 0) return cmp;
        return (b.reportDate).compareTo(a.reportDate);
      });

      if (mounted) {
        setState(() {
          _reports = reports;
          _projectNames = projMap;
          _workerNames = workMap;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _reports = [];
          _isLoading = false;
        });
      }
    }
  }

  String _tradeLabel(String trade) {
    try {
      return Trade.values.firstWhere((t) => t.name == trade).label;
    } catch (_) {
      return trade;
    }
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${dt.month}月${dt.day}日';
  }

  Future<void> _deleteReport(WorkReport report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条报工记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final repo = ref.read(workReportRepositoryProvider);
      await repo.delete(report.id);
      _loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('报工管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '新增报工',
            onPressed: () async {
              await context.push('/reports/add');
              _loadAll(); // Reload after returning from add form
            },
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: '加载中...')
          : _reports.isEmpty
              ? EmptyState(
                  icon: Icons.assignment_outlined,
                  title: '暂无报工记录',
                  subtitle: '点击右上角添加报工',
                  actionLabel: '新增报工',
                  onAction: () async {
                    await context.push('/reports/add');
                    _loadAll();
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: _reports.length,
                  itemBuilder: (context, index) {
                    final report = _reports[index];
                    final projectName =
                        _projectNames[report.projectId] ?? report.projectId;
                    final workerName =
                        _workerNames[report.workerId] ?? '未知工人';

                    // Show group header when project changes
                    final showHeader = index == 0 ||
                        _reports[index - 1].projectId != report.projectId;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showHeader)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 16, color: Colors.blue),
                                const SizedBox(width: 6),
                                Text(
                                  projectName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        _ReportCard(
                          report: report,
                          projectName: projectName,
                          workerName: workerName,
                          tradeLabel: _tradeLabel(report.trade),
                          dateText: _formatDate(report.reportDate),
                          onDelete: () => _deleteReport(report),
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final WorkReport report;
  final String projectName;
  final String workerName;
  final String tradeLabel;
  final String dateText;
  final VoidCallback onDelete;

  const _ReportCard({
    required this.report,
    required this.projectName,
    required this.workerName,
    required this.tradeLabel,
    required this.dateText,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: project name + date + delete
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 15, color: Colors.blue),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    projectName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  dateText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.disabledColor,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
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

            // Worker + trade
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  workerName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    tradeLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),

            // Description
            const SizedBox(height: 6),
            Text(
              report.description,
              style: theme.textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            // Amount
            const SizedBox(height: 6),
            Text(
              '\u{FFE5}${report.amount.toStringAsFixed(2)}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
