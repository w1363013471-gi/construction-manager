import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_enums.dart';
import '../../widgets/stat_card.dart';

class ReportStatsPage extends StatefulWidget {
  const ReportStatsPage({super.key});

  @override
  State<ReportStatsPage> createState() => _ReportStatsPageState();
}

class _ReportStatsPageState extends State<ReportStatsPage> {
  bool _isLoading = true;

  // Placeholder stats data
  int _monthlyCount = 0;
  double _monthlyTotal = 0;
  double _dailyAverage = 0;
  List<Map<String, dynamic>> _projectStats = [];
  List<Map<String, dynamic>> _tradeStats = [];
  List<Map<String, dynamic>> _workerStats = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    // TODO: Replace with ViewModel/Repository call
    await Future.delayed(const Duration(milliseconds: 300));
    _monthlyCount = 45;
    _monthlyTotal = 128500.0;
    _dailyAverage = _monthlyCount > 0
        ? _monthlyTotal / 30
        : 0;
    _projectStats = [
      {'name': '阳光花园1-101', 'total': 45000.0},
      {'name': '翡翠湾2-303', 'total': 32000.0},
      {'name': '碧桂园5-201', 'total': 51500.0},
    ];
    _tradeStats = [
      {'trade': 'plumber', 'total': 38000.0},
      {'trade': 'tiler', 'total': 52000.0},
      {'trade': 'carpenter', 'total': 38500.0},
    ];
    _workerStats = [
      {'name': '张师傅', 'total': 25000.0},
      {'name': '李师傅', 'total': 32000.0},
      {'name': '王师傅', 'total': 18000.0},
    ];
    setState(() => _isLoading = false);
  }

  String _tradeLabel(String trade) {
    try {
      return Trade.values.firstWhere((t) => t.name == trade).label;
    } catch (_) {
      return trade;
    }
  }

  Future<void> _export() async {
    // TODO: Integrate with export_utils
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('导出功能开发中...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('报工统计'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Summary cards
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: '本月报工数',
                          value: '$_monthlyCount',
                          icon: Icons.assignment_turned_in_outlined,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: '本月总金额',
                          value:
                              '\u{FFE5}${_monthlyTotal.toStringAsFixed(0)}',
                          icon: Icons.account_balance_wallet_outlined,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StatCard(
                    title: '日均金额',
                    value:
                        '\u{FFE5}${_dailyAverage.toStringAsFixed(0)}',
                    icon: Icons.trending_up_outlined,
                    color: AppColors.warning,
                  ),
                  const SizedBox(height: 24),

                  // By project
                  _StatsSection(
                    title: '按工地统计',
                    children: _projectStats.map((s) {
                      return _StatRow(
                        label: s['name'] as String,
                        value:
                            '\u{FFE5}${(s['total'] as double).toStringAsFixed(0)}',
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // By trade
                  _StatsSection(
                    title: '按工种统计',
                    children: _tradeStats.map((s) {
                      return _StatRow(
                        label: _tradeLabel(s['trade'] as String),
                        value:
                            '\u{FFE5}${(s['total'] as double).toStringAsFixed(0)}',
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // By worker
                  _StatsSection(
                    title: '按工人统计',
                    children: _workerStats.map((s) {
                      return _StatRow(
                        label: s['name'] as String,
                        value:
                            '\u{FFE5}${(s['total'] as double).toStringAsFixed(0)}',
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Export button
                  OutlinedButton.icon(
                    onPressed: _export,
                    icon: const Icon(Icons.file_download_outlined),
                    label: const Text('导出报表'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _StatsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
