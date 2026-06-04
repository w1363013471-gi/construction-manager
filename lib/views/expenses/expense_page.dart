import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/expense.dart';
import '../../models/work_report.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_enums.dart';
import '../../viewmodels/providers/repository_providers.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class ExpensePage extends ConsumerStatefulWidget {
  final String projectId;

  const ExpensePage({super.key, required this.projectId});

  @override
  ConsumerState<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends ConsumerState<ExpensePage> {
  List<Expense> _expenses = [];
  List<WorkReport> _reports = [];
  bool _isLoading = true;

  double get _totalExpense {
    final expenseSum =
        _expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final reportSum =
        _reports.fold<double>(0, (sum, r) => sum + r.amount);
    return expenseSum + reportSum;
  }

  double get _laborTotal =>
      _reports.fold<double>(0, (sum, r) => sum + r.amount);

  double get _materialTotal => _expenses
      .where((e) => e.category == 'material')
      .fold<double>(0, (sum, e) => sum + e.amount);

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    try {
      final expenseRepo = ref.read(expenseRepositoryProvider);
      final reportRepo = ref.read(workReportRepositoryProvider);

      final expenses = await expenseRepo.getByProjectId(widget.projectId);
      final reports = await reportRepo.getByProjectId(widget.projectId);

      if (mounted) {
        setState(() {
          _expenses = expenses;
          _reports = reports;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _expenses = [];
          _reports = [];
          _isLoading = false;
        });
      }
    }
  }

  String _categoryLabel(String category) {
    try {
      return ExpenseCategory.values
          .firstWhere((c) => c.name == category)
          .label;
    } catch (_) {
      return category;
    }
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${dt.month}月${dt.day}日';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasData = _expenses.isNotEmpty || _reports.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('费用统计'),
      ),
      body: _isLoading
          ? const LoadingIndicator(message: '加载中...')
          : !hasData
              ? const EmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: '暂无费用记录',
                  subtitle: '报工记录中的工费会自动计入人工费',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Total card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.account_balance_wallet_outlined,
                                color: Colors.blue, size: 28),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('总费用',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.disabledColor)),
                                Text(
                                  '\u{FFE5}${_totalExpense.toStringAsFixed(0)}',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Labor + Material summary
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryCard(
                              label: '工人工费',
                              amount: _laborTotal,
                              color: AppColors.warning,
                              icon: Icons.person_outline,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SummaryCard(
                              label: '材料费',
                              amount: _materialTotal,
                              color: AppColors.success,
                              icon: Icons.inventory_2_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Worker wages section (from reports)
                      if (_reports.isNotEmpty) ...[
                        _SectionHeader(
                          title: '工人工费明细（来自报工记录）',
                          icon: Icons.person_outline,
                          total: _laborTotal,
                        ),
                        ..._reports.map((r) => Card(
                              margin: const EdgeInsets.only(bottom: 6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        r.description,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '\u{FFE5}${r.amount.toStringAsFixed(0)}',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatDate(r.reportDate),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            )),
                        const SizedBox(height: 16),
                      ],

                      // Other expenses
                      if (_expenses.isNotEmpty) ...[
                        _SectionHeader(
                          title: '其他费用',
                          icon: Icons.receipt_long_outlined,
                          total: _expenses.fold<double>(
                              0, (sum, e) => sum + e.amount),
                        ),
                        ..._expenses.map((e) => Card(
                              margin: const EdgeInsets.only(bottom: 6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        e.description,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary
                                            .withOpacity(0.1),
                                        borderRadius:
                                            BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        _categoryLabel(e.category),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\u{FFE5}${e.amount.toStringAsFixed(0)}',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                      ],
                    ],
                  ),
                ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '\u{FFE5}${amount.toStringAsFixed(0)}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final double total;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '\u{FFE5}${total.toStringAsFixed(0)}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
