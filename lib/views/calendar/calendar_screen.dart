import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/study_task.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/task_tile.dart';
import '../tasks/task_details_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            child: TableCalendar<StudyTask>(
              firstDay: DateTime.now().subtract(const Duration(days: 365)),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: study.selectedDate,
              selectedDayPredicate: (day) {
                final selected = study.selectedDate;
                return selected.year == day.year &&
                    selected.month == day.month &&
                    selected.day == day.day;
              },
              eventLoader: (day) {
                return study.tasks
                    .where(
                      (task) =>
                          task.deadline.year == day.year &&
                          task.deadline.month == day.month &&
                          task.deadline.day == day.day,
                    )
                    .toList();
              },
              onDaySelected: (selectedDay, focusedDay) =>
                  study.selectDate(selectedDay),
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Deadlines'),
          const SizedBox(height: 8),
          if (study.tasksForSelectedDate().isEmpty)
            const GlassCard(child: Text('No deadlines selected for this day.'))
          else
            ...study.tasksForSelectedDate().map(
                  (task) => Padding(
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
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
