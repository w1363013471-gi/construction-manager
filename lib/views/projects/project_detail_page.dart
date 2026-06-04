import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/project_detail_viewmodel.dart';
import '../../viewmodels/providers/repository_providers.dart';
import '../../models/toilet_distance.dart';
import '../../models/bathroom_fixture.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/uuid_utils.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state.dart';

class ProjectDetailPage extends ConsumerWidget {
  final String projectId;

  const ProjectDetailPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailViewModelProvider(projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('工地详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/projects/$projectId/edit'),
          ),
        ],
      ),
      body: projectAsync.when(
        loading: () => const LoadingIndicator(),
        error: (error, _) => Center(
          child: EmptyState(
            icon: Icons.error_outline,
            title: '加载失败',
            subtitle: error.toString(),
            actionLabel: '重试',
            onAction: () => ref
                .read(projectDetailViewModelProvider(projectId).notifier)
                .loadProject(projectId),
          ),
        ),
        data: (project) {
          if (project == null) {
            return const EmptyState(
              icon: Icons.folder_off_outlined,
              title: '工地不存在',
              subtitle: '该工地可能已被删除',
            );
          }
          return _ProjectDetailBody(project: project);
        },
      ),
    );
  }
}

class _ProjectDetailBody extends StatelessWidget {
  final dynamic project;

  const _ProjectDetailBody({required this.project});

  String _statusLabel(String status) {
    try {
      return ProjectStatus.values.firstWhere((s) => s.name == status).label;
    } catch (_) {
      return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = AppColors.statusColor(project.status);
    final projectId = project.id as String;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project info card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          project.communityName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _statusLabel(project.status),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _InfoRow(
                      label: '楼号单元',
                      value:
                          '${project.buildingNumber}-${project.unitNumber}${project.roomNumber}'),
                  _InfoRow(label: '业主', value: project.ownerName),
                  _InfoRow(
                      label: '面积',
                      value: project.buildingArea != null
                          ? '${project.buildingArea!.toStringAsFixed(1)}㎡'
                          : '未设置'),
                  _InfoRow(
                      label: '开工日期',
                      value: project.startDate != null
                          ? AppDateUtils.format(project.startDate!)
                          : '未设置'),
                  _InfoRow(
                      label: '预计完工',
                      value: project.expectedEndDate != null
                          ? AppDateUtils.format(project.expectedEndDate!)
                          : '未设置'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 坑距 & 浴室柜 section
          _ToiletAndCabinetSection(projectId: projectId),
          const SizedBox(height: 12),

          // Quick action grid
          Text(
            '快捷操作',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.85,
            children: [
              _QuickActionTile(
                icon: Icons.people,
                label: '工人',
                color: Colors.indigo,
                onTap: () =>
                    context.push('/projects/$projectId/workers'),
              ),
              _QuickActionTile(
                icon: Icons.edit_note,
                label: '报工',
                color: Colors.orange,
                onTap: () =>
                    context.push('/projects/$projectId/reports'),
              ),
              _QuickActionTile(
                icon: Icons.inventory_2,
                label: '下料',
                color: Colors.teal,
                onTap: () =>
                    context.push('/projects/$projectId/materials'),
              ),
              _QuickActionTile(
                icon: Icons.straighten,
                label: '坑距',
                color: Colors.purple,
                onTap: () =>
                    context.push('/projects/$projectId/toilets'),
              ),
              _QuickActionTile(
                icon: Icons.attach_money,
                label: '费用',
                color: Colors.red,
                onTap: () =>
                    context.push('/projects/$projectId/expenses'),
              ),
              _QuickActionTile(
                icon: Icons.checklist,
                label: '待办',
                color: Colors.amber.shade700,
                onTap: () =>
                    context.push('/projects/$projectId/todos'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 坑距 & 浴室柜 inline section ──
class _ToiletAndCabinetSection extends ConsumerStatefulWidget {
  final String projectId;

  const _ToiletAndCabinetSection({required this.projectId});

  @override
  ConsumerState<_ToiletAndCabinetSection> createState() =>
      _ToiletAndCabinetSectionState();
}

class _ToiletAndCabinetSectionState
    extends ConsumerState<_ToiletAndCabinetSection> {
  List<ToiletDistance> _toilets = [];
  List<BathroomFixture> _cabinets = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final toiletRepo = ref.read(toiletRepositoryProvider);
      final bathroomRepo = ref.read(bathroomRepositoryProvider);
      final toilets = await toiletRepo.getByProjectId(widget.projectId);
      final fixtures = await bathroomRepo.getByProjectId(widget.projectId);
      if (mounted) {
        setState(() {
          _toilets = toilets;
          _cabinets =
              fixtures.where((f) => f.fixtureType == 'vanity').toList();
          _loaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  Future<void> _addToilet() async {
    final distController = TextEditingController();
    String selectedBathroom = '主卫';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('添加马桶坑距'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 主卫/客卫 toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('主卫'),
                    selected: selectedBathroom == '主卫',
                    onSelected: (_) =>
                        setDialogState(() => selectedBathroom = '主卫'),
                    selectedColor: Colors.blue.withOpacity(0.2),
                  ),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('客卫'),
                    selected: selectedBathroom == '客卫',
                    onSelected: (_) =>
                        setDialogState(() => selectedBathroom = '客卫'),
                    selectedColor: Colors.blue.withOpacity(0.2),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: distController,
                decoration: const InputDecoration(
                  labelText: '坑距',
                  suffixText: 'mm',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      final toiletRepo = ref.read(toiletRepositoryProvider);
      final now = AppDateUtils.now();
      await toiletRepo.insert(ToiletDistance(
        id: UuidUtils.generate(),
        projectId: widget.projectId,
        bathroomName: selectedBathroom,
        distance: double.tryParse(distController.text),
        createdAt: now,
        updatedAt: now,
      ));
      _load();
    }
  }

  Future<void> _addCabinet() async {
    final brandController = TextEditingController();
    final sizeController = TextEditingController();
    String selectedCabinetBathroom = '主卫';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('添加浴室柜'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 主卫/客卫 toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('主卫'),
                    selected: selectedCabinetBathroom == '主卫',
                    onSelected: (_) => setDialogState(
                        () => selectedCabinetBathroom = '主卫'),
                    selectedColor: Colors.teal.withOpacity(0.2),
                  ),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('客卫'),
                    selected: selectedCabinetBathroom == '客卫',
                    onSelected: (_) => setDialogState(
                        () => selectedCabinetBathroom = '客卫'),
                    selectedColor: Colors.teal.withOpacity(0.2),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: brandController,
                decoration: const InputDecoration(labelText: '品牌/型号'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sizeController,
                decoration: const InputDecoration(
                  labelText: '尺寸',
                  hintText: '如: 800x500',
                  suffixText: 'mm',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      final bathroomRepo = ref.read(bathroomRepositoryProvider);
      final now = AppDateUtils.now();
      await bathroomRepo.insert(BathroomFixture(
        id: UuidUtils.generate(),
        projectId: widget.projectId,
        fixtureType: 'vanity',
        brand: brandController.text.trim().isEmpty
            ? '未指定'
            : brandController.text.trim(),
        model: sizeController.text.trim().isEmpty
            ? null
            : sizeController.text.trim(),
        notes: selectedCabinetBathroom,
        quantity: 1,
        createdAt: now,
        updatedAt: now,
      ));
      _load();
    }
  }

  Future<void> _deleteToilet(String id) async {
    final toiletRepo = ref.read(toiletRepositoryProvider);
    await toiletRepo.delete(id);
    _load();
  }

  Future<void> _deleteCabinet(String id) async {
    final bathroomRepo = ref.read(bathroomRepositoryProvider);
    await bathroomRepo.delete(id);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 坑距
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.straighten, size: 18, color: Colors.purple),
                    const SizedBox(width: 6),
                    Text('马桶坑距',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  onPressed: _addToilet,
                  tooltip: '添加坑距',
                ),
              ],
            ),
            if (!_loaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_toilets.isEmpty)
              Text('未记录',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.disabledColor))
            else
              ..._toilets.map((t) => Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Text(t.bathroomName,
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(width: 8),
                        Text(
                          t.distance != null
                              ? '${t.distance!.toStringAsFixed(0)} mm'
                              : '未测量',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _deleteToilet(t.id),
                          child: const Icon(Icons.close,
                              size: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )),
            const Divider(height: 24),

            // 浴室柜
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.countertops_outlined,
                        size: 18, color: Colors.teal),
                    const SizedBox(width: 6),
                    Text('浴室柜',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  onPressed: _addCabinet,
                  tooltip: '添加浴室柜',
                ),
              ],
            ),
            if (!_loaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_cabinets.isEmpty)
              Text('未记录',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.disabledColor))
            else
              ..._cabinets.map((c) => Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Text(c.notes ?? '未指定',
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(width: 8),
                        Text(c.brand ?? '未指定',
                            style: theme.textTheme.bodySmall),
                        if (c.model != null) ...[
                          const SizedBox(width: 8),
                          Text('${c.model!}mm',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              )),
                        ],
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _deleteCabinet(c.id),
                          child: const Icon(Icons.close,
                              size: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.disabledColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
