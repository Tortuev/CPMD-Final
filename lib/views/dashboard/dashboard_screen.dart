import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/task_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();
    final user = context.watch<AuthViewModel>().user;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi, ${user?.name.split(' ').first ?? 'Student'}',
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text('Your learning cockpit is ready.', style: text.bodySmall),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.15),
              child: Text(
                (user?.name.isNotEmpty ?? false) ? user!.name[0] : 'S',
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: study.load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _HeroProgress(study: study),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                return GridView.count(
                  crossAxisCount: wide ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: wide ? 1.2 : 1.05,
                  children: [
                    MetricCard(
                      title: 'Daily progress',
                      value: '${(study.dailyProgress * 100).round()}%',
                      icon: Icons.track_changes_rounded,
                      color: AppTheme.primary,
                    ),
                    MetricCard(
                      title: 'Study today',
                      value: '${study.studyMinutesToday}m',
                      icon: Icons.timer_rounded,
                      color: AppTheme.cyan,
                    ),
                    MetricCard(
                      title: 'Focus score',
                      value: study.focusScore.round().toString(),
                      icon: Icons.bolt_rounded,
                      color: AppTheme.amber,
                    ),
                    MetricCard(
                      title: 'Streak',
                      value: '${study.streak} days',
                      icon: Icons.local_fire_department_rounded,
                      color: AppTheme.coral,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Upcoming Tasks'),
            const SizedBox(height: 8),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final task in study.activeTasks.take(4))
                    TaskTile(
                      task: task,
                      onToggle: () => study.toggleTask(task),
                    ),
                  if (study.activeTasks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'All tasks are completed. Enjoy the quiet victory.',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Weekly Focus'),
            const SizedBox(height: 8),
            GlassCard(
              child: SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            return Text(labels[value.toInt().clamp(0, 6)]);
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < study.weeklyFocusMinutes.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: study.weeklyFocusMinutes[i].toDouble(),
                              width: 18,
                              borderRadius: BorderRadius.circular(5),
                              gradient: AppTheme.premiumGradient(),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroProgress extends StatelessWidget {
  const _HeroProgress({required this.study});

  final StudyViewModel study;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: AppTheme.premiumGradient(opacity: 0.96),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today plan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${study.activeTasks.length} active tasks',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${study.urgentTasks.length} urgent, ${study.notes.length} notes, ${study.sessions.length} focus sessions',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 98,
            height: 98,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: study.dailyProgress,
                  strokeWidth: 10,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                Center(
                  child: Text(
                    '${(study.dailyProgress * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.05, end: 0);
  }
}
