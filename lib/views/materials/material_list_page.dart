import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/project.dart';
import '../../models/material_order.dart';
import '../../core/constants/app_enums.dart';
import '../../viewmodels/providers/repository_providers.dart';
import '../../core/utils/uuid_utils.dart';
import '../../core/utils/date_utils.dart' as du;
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class MaterialListPage extends ConsumerStatefulWidget {
  final String? projectId;

  const MaterialListPage({super.key, this.projectId});

  @override
  ConsumerState<MaterialListPage> createState() => _MaterialListPageState();
}

class _MaterialListPageState extends ConsumerState<MaterialListPage> {
  List<MaterialOrder> _orders = [];
  Map<String, String> _projectNames = {};
  List<Project> _projects = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    try {
      final orderRepo = ref.read(materialRepositoryProvider);
      final projectRepo = ref.read(projectRepositoryProvider);

      final orders = await orderRepo.getAll();
      final projects = await projectRepo.getAll();

      // Sort projects by name for grouping
      projects.sort((a, b) => a.name.compareTo(b.name));

      final projMap = <String, String>{};
      for (final p in projects) {
        projMap[p.id] = p.name;
      }

      if (mounted) {
        setState(() {
          _orders = orders;
          _projects = projects;
          _projectNames = projMap;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _orders = [];
          _projects = [];
          _isLoading = false;
        });
      }
    }
  }

  /// Check if a specific category is ordered for a project
  bool _isCategoryOrdered(String projectId, String categoryName) {
    return _orders.any(
      (o) => o.projectId == projectId && o.category == categoryName,
    );
  }

  /// Find the order record for a project+category combination
  MaterialOrder? _findOrder(String projectId, String categoryName) {
    try {
      return _orders.firstWhere(
        (o) => o.projectId == projectId && o.category == categoryName,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _toggleCategory(
      Project project, MaterialCategory category) async {
    final repo = ref.read(materialRepositoryProvider);
    final existing = _findOrder(project.id, category.name);

    if (existing != null) {
      await repo.delete(existing.id);
    } else {
      final now = du.AppDateUtils.now();
      final order = MaterialOrder(
        id: UuidUtils.generate(),
        projectId: project.id,
        category: category.name,
        materialName: '${category.label} - ${project.name}',
        orderDate: now.substring(0, 10),
        status: 'ordered',
        createdAt: now,
        updatedAt: now,
      );
      await repo.insert(order);
    }
    await _loadAll();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = MaterialCategory.values.toList();
    // Split categories into two rows for better display
    final midPoint = (categories.length / 2).ceil();
    final row1 = categories.sublist(0, midPoint);
    final row2 = categories.sublist(midPoint);

    return Scaffold(
      appBar: AppBar(
        title: const Text('下料管理'),
      ),
      body: _isLoading
          ? const LoadingIndicator(message: '加载中...')
          : _projects.isEmpty
              ? const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: '暂无工地',
                  subtitle: '请先添加工地项目',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: _projects.length,
                  itemBuilder: (context, index) {
                    final project = _projects[index];
                    final projectName =
                        _projectNames[project.id] ?? project.id;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Project name header
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 16, color: Colors.blue),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    projectName,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '业主: ${project.ownerName}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.disabledColor,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16),

                            // Category toggles - row 1
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: row1.map((cat) {
                                final ordered = _isCategoryOrdered(
                                    project.id, cat.name);
                                return _CategoryChip(
                                  label: cat.label,
                                  ordered: ordered,
                                  onTap: () =>
                                      _toggleCategory(project, cat),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 4),
                            // Category toggles - row 2
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: row2.map((cat) {
                                final ordered = _isCategoryOrdered(
                                    project.id, cat.name);
                                return _CategoryChip(
                                  label: cat.label,
                                  ordered: ordered,
                                  onTap: () =>
                                      _toggleCategory(project, cat),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool ordered;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.ordered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: ordered ? Colors.green.withOpacity(0.12) : null,
          border: Border.all(
            color: ordered ? Colors.green : Colors.grey.shade300,
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ordered ? Icons.check_circle : Icons.circle_outlined,
              size: 14,
              color: ordered ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: ordered ? FontWeight.w600 : FontWeight.normal,
                color: ordered ? Colors.green.shade700 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
