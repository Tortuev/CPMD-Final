import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/study_task.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.task});

  final StudyTask task;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            tooltip: 'Delete task',
            onPressed: () async {
              await context.read<StudyViewModel>().deleteTask(task.id);
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            gradient: AppTheme.premiumGradient(opacity: 0.92),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  task.description.isEmpty
                      ? 'No description'
                      : task.description,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.folder_rounded,
                  label: 'Category',
                  value: task.category,
                ),
                _DetailRow(
                  icon: Icons.flag_rounded,
                  label: 'Priority',
                  value: task.priority.label,
                ),
                _DetailRow(
                  icon: Icons.event_rounded,
                  label: 'Deadline',
                  value: DateFormatter.day(task.deadline),
                ),
                _DetailRow(
                  icon: Icons.timer_rounded,
                  label: 'Estimated time',
                  value: '${task.estimatedMinutes} minutes',
                ),
                const _DetailRow(
                  icon: Icons.cloud_done_rounded,
                  label: 'Cloud sync',
                  value: 'Firebase-ready repository',
                ),
                const _DetailRow(
                  icon: Icons.offline_bolt_rounded,
                  label: 'Offline',
                  value: 'Saved in Hive cache',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => context.read<StudyViewModel>().toggleTask(task),
            icon: Icon(
              task.isCompleted
                  ? Icons.undo_rounded
                  : Icons.check_circle_rounded,
            ),
            label: Text(task.isCompleted ? 'Mark as active' : 'Complete task'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
