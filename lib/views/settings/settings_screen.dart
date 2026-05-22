import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/notification_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/theme_viewmodel.dart';
import '../../widgets/glass_card.dart';

import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeViewModel>();
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Text(
                  (auth.user?.name.isNotEmpty ?? false)
                      ? auth.user!.name[0]
                      : 'S',
                ),
              ),
              title: Text(auth.user?.name ?? 'Student'),
              subtitle: Text(auth.user?.email ?? 'Offline account'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark mode'),
                  secondary: const Icon(Icons.dark_mode_rounded),
                  value: theme.isDark,
                  onChanged: theme.setDarkMode,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notifications'),
                  subtitle: const Text('Deadline and focus reminders'),
                  secondary: const Icon(Icons.notifications_active_rounded),
                  value: theme.notificationsEnabled,
                  onChanged: theme.setNotificationsEnabled,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('Language'),
                  subtitle: Text(theme.language),
                  trailing: DropdownButton<String>(
                    value: theme.language,
                    items: const [
                      DropdownMenuItem(
                        value: 'English',
                        child: Text('English'),
                      ),
                      DropdownMenuItem(value: 'Kazakh', child: Text('Kazakh')),
                      DropdownMenuItem(
                        value: 'Russian',
                        child: Text('Russian'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) theme.setLanguage(value);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              children: [
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.cloud_sync_rounded),
                  title: Text('Firebase sync'),
                  subtitle: Text(
                    'Auth, Firestore, Storage and Messaging ready',
                  ),
                  trailing: Icon(Icons.check_circle_rounded),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.offline_bolt_rounded),
                  title: Text('Offline mode'),
                  subtitle: Text(
                    'Hive cache and SharedPreferences enabled',
                  ),
                  trailing: Icon(Icons.check_circle_rounded),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notification_add_rounded),
                  title: const Text('Test focus reminder'),
                  onTap: theme.notificationsEnabled
                      ? context.read<NotificationService>().showFocusReminder
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await context.read<AuthViewModel>().signOut();
              
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
