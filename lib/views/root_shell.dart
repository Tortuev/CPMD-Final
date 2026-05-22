import 'package:flutter/material.dart';

import 'analytics/analytics_screen.dart';
import 'assistant/assistant_screen.dart';
import 'calendar/calendar_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'focus/focus_screen.dart';
import 'notes/notes_screen.dart';
import 'settings/settings_screen.dart';
import 'tasks/tasks_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  static const route = '/app';

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  final _screens = const [
    DashboardScreen(),
    TasksScreen(),
    CalendarScreen(),
    FocusScreen(),
    NotesScreen(),
    AnalyticsScreen(),
    AssistantScreen(),
    SettingsScreen(),
  ];

  final _destinations = const [
    _Destination('Dashboard', Icons.dashboard_rounded),
    _Destination('Tasks', Icons.task_alt_rounded),
    _Destination('Calendar', Icons.calendar_month_rounded),
    _Destination('Focus', Icons.timer_rounded),
    _Destination('Notes', Icons.sticky_note_2_rounded),
    _Destination('Stats', Icons.insights_rounded),
    _Destination('AI', Icons.auto_awesome_rounded),
    _Destination('Settings', Icons.settings_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;

        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (value) =>
                      setState(() => _index = value),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final destination in _destinations)
                      NavigationRailDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.icon),
                        label: Text(destination.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _screens[_index]),
              ],
            ),
          );
        }

        return Scaffold(
          body: _screens[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            destinations: [
              for (final destination in _destinations)
                NavigationDestination(
                  icon: Icon(destination.icon),
                  label: destination.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon);
  final String label;
  final IconData icon;
}
