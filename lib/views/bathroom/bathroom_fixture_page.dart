import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/bathroom_fixture.dart';
import '../../core/constants/app_enums.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class BathroomFixturePage extends StatefulWidget {
  final String projectId;

  const BathroomFixturePage({super.key, required this.projectId});

  @override
  State<BathroomFixturePage> createState() => _BathroomFixturePageState();
}

class _BathroomFixturePageState extends State<BathroomFixturePage> {
  List<BathroomFixture> _fixtures = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFixtures();
  }

  Future<void> _loadFixtures() async {
    setState(() => _isLoading = true);
    // TODO: Replace with ViewModel/Repository call
    await Future.delayed(const Duration(milliseconds: 300));
    _fixtures = [
      BathroomFixture(
        id: '1',
        projectId: widget.projectId,
        fixtureType: 'toilet',
        brand: 'TOTO',
        model: 'CW988',
        quantity: 2,
        installStatus: 'installed',
        notes: '主卫+次卫',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      BathroomFixture(
        id: '2',
        projectId: widget.projectId,
        fixtureType: 'shower',
        brand: '科勒',
        model: 'K-1234',
        quantity: 2,
        installStatus: 'pending',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
      BathroomFixture(
        id: '3',
        projectId: widget.projectId,
        fixtureType: 'vanity',
        brand: '恒洁',
        model: 'HG-800',
        quantity: 1,
        installStatus: 'installed',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      ),
    ];
    setState(() => _isLoading = false);
  }

  String _fixtureTypeLabel(String type) {
    try {
      return FixtureType.values.firstWhere((t) => t.name == type).label;
    } catch (_) {
      return type;
    }
  }

  IconData _fixtureIcon(String type) {
    switch (type) {
      case 'toilet':
        return Icons.wc;
      case 'shower':
        return Icons.shower;
      case 'vanity':
        return Icons.countertops_outlined;
      case 'floorDrain':
        return Icons.water_damage_outlined;
      case 'faucet':
        return Icons.water_outlined;
      case 'mirrorCabinet':
        return Icons.camera_outdoor;
      default:
        return Icons.build_outlined;
    }
  }

  Color _installStatusColor(String? status) {
    switch (status) {
      case 'installed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _installStatusLabel(String? status) {
    switch (status) {
      case 'installed':
        return '已安装';
      case 'pending':
        return '待安装';
      default:
        return status ?? '未知';
    }
  }

  Map<String, List<BathroomFixture>> get _groupedFixtures {
    final map = <String, List<BathroomFixture>>{};
    for (final f in _fixtures) {
      final key = f.fixtureType;
      map.putIfAbsent(key, () => []).add(f);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('卫浴管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '添加卫浴',
            onPressed: () {
              // TODO: Navigate to fixture form
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('添加卫浴功能开发中')),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: '加载中...')
          : _fixtures.isEmpty
              ? EmptyState(
                  icon: Icons.bathtub_outlined,
                  title: '暂无卫浴记录',
                  subtitle: '点击右上角添加卫浴',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: _groupedFixtures.entries.length,
                  itemBuilder: (context, index) {
                    final entry =
                        _groupedFixtures.entries.elementAt(index);
                    final type = entry.key;
                    final items = entry.value;
                    return _FixtureGroup(
                      typeLabel: _fixtureTypeLabel(type),
                      typeIcon: _fixtureIcon(type),
                      fixtures: items,
                      statusColor: _installStatusColor,
                      statusLabel: _installStatusLabel,
                    );
                  },
                ),
    );
  }
}

class _FixtureGroup extends StatelessWidget {
  final String typeLabel;
  final IconData typeIcon;
  final List<BathroomFixture> fixtures;
  final Color Function(String?) statusColor;
  final String Function(String?) statusLabel;

  const _FixtureGroup({
    required this.typeLabel,
    required this.typeIcon,
    required this.fixtures,
    required this.statusColor,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(typeIcon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                typeLabel,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        ...fixtures.map((f) => _FixtureCard(
              fixture: f,
              statusColor: statusColor(f.installStatus),
              statusText: statusLabel(f.installStatus),
            )),
      ],
    );
  }
}

class _FixtureCard extends StatelessWidget {
  final BathroomFixture fixture;
  final Color statusColor;
  final String statusText;

  const _FixtureCard({
    required this.fixture,
    required this.statusColor,
    required this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fixture.brand ?? '未指定品牌',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (fixture.model != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '型号: ${fixture.model}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (fixture.quantity > 1) ...[
                    const SizedBox(height: 2),
                    Text(
                      '数量: ${fixture.quantity}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
