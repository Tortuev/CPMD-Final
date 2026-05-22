import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/study_task.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/task_tile.dart';
import 'task_details_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Urgent'),
            Tab(text: 'Done'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Task'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ReorderableTaskList(tasks: study.activeTasks, allowReorder: true),
          _TaskList(tasks: study.urgentTasks),
          _TaskList(tasks: study.completedTasks),
        ],
      ),
    );
  }

  Future<void> _openTaskEditor(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _TaskEditor(),
    );
  }
}

class _ReorderableTaskList extends StatelessWidget {
  const _ReorderableTaskList({required this.tasks, required this.allowReorder});

  final List<StudyTask> tasks;
  final bool allowReorder;

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();

    if (tasks.isEmpty) return const _EmptyTasks();

    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      onReorder: allowReorder ? study.reorderTasks : (_, __) {},
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          key: ValueKey(task.id),
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            padding: EdgeInsets.zero,
            child: TaskTile(
              task: task,
              onToggle: () => study.toggleTask(task),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TaskDetailsScreen(task: task),
                ),
              ),
              trailing: const Icon(Icons.drag_handle_rounded),
            ),
          ),
        );
      },
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({required this.tasks});

  final List<StudyTask> tasks;

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();
    if (tasks.isEmpty) return const _EmptyTasks();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final task = tasks[index];
        return GlassCard(
          padding: EdgeInsets.zero,
          child: TaskTile(
            task: task,
            onToggle: () => study.toggleTask(task),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task)),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemCount: tasks.length,
    );
  }
}

class _TaskEditor extends StatefulWidget {
  const _TaskEditor();

  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = AppConstants.categories.first;
  TaskPriority _priority = TaskPriority.medium;
  DateTime _deadline = DateTime.now().add(const Duration(days: 1));
  double _minutes = 45;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'New Smart Task'),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                prefixIcon: Icon(Icons.title_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.folder_rounded),
              ),
              items: AppConstants.categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: 12),
            SegmentedButton<TaskPriority>(
              segments: TaskPriority.values
                  .map(
                    (priority) => ButtonSegment(
                      value: priority,
                      label: Text(priority.label),
                    ),
                  )
                  .toList(),
              selected: {_priority},
              onSelectionChanged: (value) =>
                  setState(() => _priority = value.first),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text(
                'Deadline: ${_deadline.month}/${_deadline.day}/${_deadline.year}',
              ),
              trailing: const Icon(Icons.edit_calendar_rounded),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _deadline,
                  firstDate: DateTime.now().subtract(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) setState(() => _deadline = picked);
              },
            ),
            Text('Estimated minutes: ${_minutes.round()}'),
            Slider(
              value: _minutes,
              min: 15,
              max: 180,
              divisions: 11,
              label: '${_minutes.round()} min',
              onChanged: (value) => setState(() => _minutes = value),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () async {
                if (_titleController.text.trim().isEmpty) return;
                await context.read<StudyViewModel>().addTask(
                      title: _titleController.text.trim(),
                      description: _descriptionController.text.trim(),
                      category: _category,
                      deadline: _deadline,
                      priority: _priority,
                      estimatedMinutes: _minutes.round(),
                    );
                if (context.mounted) Navigator.of(context).pop();
              },
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Save with AI priority'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('No tasks here yet.'),
      ),
    );
  }
}
