import 'package:flutter/material.dart';
import '../models/material_order.dart';
import '../core/constants/app_enums.dart';

class MaterialCard extends StatelessWidget {
  final MaterialOrder order;
  final String? projectName;
  final VoidCallback? onTap;

  const MaterialCard({
    super.key,
    required this.order,
    this.projectName,
    this.onTap,
  });

  String _categoryLabel(String cat) {
    try {
      return MaterialCategory.values.firstWhere((c) => c.name == cat).label;
    } catch (_) {
      return cat;
    }
  }

  String _statusLabel(String status) {
    try {
      return OrderStatus.values.firstWhere((s) => s.name == status).label;
    } catch (_) {
      return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pendingMeasure':
      case 'pendingOrder':
        return Colors.orange;
      case 'ordered':
        return Colors.blue;
      case 'arrived':
        return Colors.green;
      case 'installed':
        return Colors.teal;
      case 'accepted':
        return Colors.green.shade700;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spec = order.specification ?? order.dimensions ?? '';

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _categoryLabel(order.category),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  if (projectName != null) ...[
                    const SizedBox(width: 8),
                    Text('|  $projectName', style: theme.textTheme.bodySmall),
                  ],
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _statusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _statusLabel(order.status),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _statusColor(order.status),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.materialName,
                style: theme.textTheme.titleSmall,
              ),
              if (spec.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(spec, style: theme.textTheme.bodySmall),
              ],
              if (order.supplier != null && order.supplier!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '供应商: ${order.supplier}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (order.orderDate != null || order.arrivalDate != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (order.orderDate != null)
                      Text('下单: ${order.orderDate!.substring(0, 10)}', style: theme.textTheme.bodySmall),
                    if (order.orderDate != null && order.arrivalDate != null)
                      const Text('  |  ', style: TextStyle(color: Colors.grey)),
                    if (order.arrivalDate != null)
                      Text('到货: ${order.arrivalDate!.substring(0, 10)}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
