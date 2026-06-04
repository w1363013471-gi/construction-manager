import 'package:flutter/material.dart';
import '../models/work_report.dart';
import '../core/constants/app_enums.dart';

class ReportCard extends StatelessWidget {
  final WorkReport report;
  final String? projectName;
  final String? workerName;
  final VoidCallback? onTap;

  const ReportCard({
    super.key,
    required this.report,
    this.projectName,
    this.workerName,
    this.onTap,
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
    final hasPhotos = report.photos != null && report.photos!.isNotEmpty;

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
                  Text(
                    report.reportDate.length >= 10
                        ? report.reportDate.substring(0, 10)
                        : report.reportDate,
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(width: 12),
                  if (workerName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$workerName · ${_tradeLabel(report.trade)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    '¥${report.amount.toStringAsFixed(0)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (hasPhotos) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.camera_alt, size: 16, color: Colors.grey),
                  ],
                ],
              ),
              if (projectName != null) ...[
                const SizedBox(height: 4),
                Text(projectName!, style: theme.textTheme.bodySmall),
              ],
              if (report.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  report.description,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
