import 'package:flutter/material.dart';
import '../models/project.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_enums.dart';
import '../core/utils/date_utils.dart';

class ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback? onTap;
  final Widget? trailing;

  const ProjectCard({
    super.key,
    required this.project,
    this.onTap,
    this.trailing,
  });

  String _statusLabel(String status) {
    try {
      return ProjectStatus.values
          .firstWhere((s) => s.name == status)
          .label;
    } catch (_) {
      return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = AppColors.statusColor(project.status);
    final address =
        '${project.buildingNumber}-${project.unitNumber}${project.roomNumber}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                  Expanded(
                    child: Text(
                      '${project.communityName} $address',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person_outline,
                      size: 14, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    project.ownerName,
                    style: theme.textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _statusLabel(project.status),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 13, color: theme.disabledColor),
                  const SizedBox(width: 4),
                  Text(
                    project.startDate != null
                        ? AppDateUtils.format(project.startDate!)
                        : '未设置',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.disabledColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.square_foot_outlined,
                      size: 13, color: theme.disabledColor),
                  const SizedBox(width: 4),
                  Text(
                    project.buildingArea != null
                        ? '${project.buildingArea!.toStringAsFixed(1)}㎡'
                        : '未设置',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.disabledColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
