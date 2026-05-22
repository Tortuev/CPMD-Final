import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/study_task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    this.onTap,
    this.trailing,
  });

  final StudyTask task;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _priorityColor(task.priority);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: Checkbox(
        value: task.isCompleted,
        onChanged: (_) => onToggle(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      title: Text(
        task.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          _ChipLabel(
            icon: Icons.folder_rounded,
            label: task.category,
            color: scheme.primary,
          ),
          _ChipLabel(
            icon: Icons.flag_rounded,
            label: task.priority.label,
            color: color,
          ),
          _ChipLabel(
            icon: Icons.schedule_rounded,
            label: DateFormatter.day(task.deadline),
            color: task.isOverdue ? AppTheme.coral : scheme.onSurfaceVariant,
          ),
        ],
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded),
    );
  }

  Color _priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return AppTheme.mint;
      case TaskPriority.medium:
        return AppTheme.cyan;
      case TaskPriority.high:
        return AppTheme.amber;
      case TaskPriority.urgent:
        return AppTheme.coral;
    }
  }
}

class _ChipLabel extends StatelessWidget {
  const _ChipLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
