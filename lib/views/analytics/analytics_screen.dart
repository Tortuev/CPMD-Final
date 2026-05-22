import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();
    final categories = study.categoryDistribution.entries.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Productivity Dashboard'),
          const SizedBox(height: 10),
          GlassCard(
            child: SizedBox(
              height: 230,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        for (var i = 0;
                            i < study.weeklyFocusMinutes.length;
                            i++)
                          FlSpot(
                            i.toDouble(),
                            study.weeklyFocusMinutes[i].toDouble(),
                          ),
                      ],
                      isCurved: true,
                      barWidth: 4,
                      color: AppTheme.cyan,
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.cyan.withValues(alpha: 0.12),
                      ),
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              return GridView.count(
                crossAxisCount: wide ? 2 : 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: wide ? 1.6 : 1.35,
                children: [
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Task Categories',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sections: [
                                for (var i = 0; i < categories.length; i++)
                                  PieChartSectionData(
                                    value: categories[i].value.toDouble(),
                                    title: categories[i].key,
                                    radius: 62,
                                    color: _palette[i % _palette.length],
                                    titleStyle: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Performance Heatmap',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              crossAxisSpacing: 6,
                              mainAxisSpacing: 6,
                            ),
                            itemCount: 35,
                            itemBuilder: (context, index) {
                              final intensity =
                                  ((index + study.studyMinutesToday) % 5) / 4;
                              return Tooltip(
                                message:
                                    '${(intensity * 100).round()}% study intensity',
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Color.lerp(
                                      Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainerHighest,
                                      AppTheme.mint,
                                      intensity,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Achievements',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                for (final achievement in study.achievements)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: achievement.unlocked
                          ? AppTheme.amber.withValues(alpha: 0.18)
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                      child: Icon(
                        achievement.unlocked
                            ? Icons.emoji_events_rounded
                            : Icons.lock_rounded,
                        color: achievement.unlocked ? AppTheme.amber : null,
                      ),
                    ),
                    title: Text(achievement.title),
                    subtitle: Text(achievement.description),
                    trailing: achievement.unlocked
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.mint,
                          )
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _palette = [
  AppTheme.primary,
  AppTheme.cyan,
  AppTheme.mint,
  AppTheme.amber,
  AppTheme.coral,
  AppTheme.indigo,
];
