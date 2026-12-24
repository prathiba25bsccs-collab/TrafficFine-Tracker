import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../services/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final s = appState.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Notification preferences',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            InfoCard(
              child: Column(
                children: [
                  _ToggleTile(
                    title: 'Due-date reminders',
                    subtitle: 'Alerts before a challan payment deadline.',
                    value: s.dueDateReminders,
                    onChanged: (v) => appState.updateSettings(
                      s.copyWith(dueDateReminders: v),
                    ),
                  ),
                  const Divider(),
                  _ToggleTile(
                    title: 'Overdue challan alerts',
                    subtitle: 'Notify when a challan passes its due date.',
                    value: s.overdueAlerts,
                    onChanged: (v) =>
                        appState.updateSettings(s.copyWith(overdueAlerts: v)),
                  ),
                  const Divider(),
                  _ToggleTile(
                    title: 'New challan alerts',
                    subtitle: 'Notify when a new challan is detected.',
                    value: s.newChallanAlerts,
                    onChanged: (v) => appState.updateSettings(
                      s.copyWith(newChallanAlerts: v),
                    ),
                  ),
                  const Divider(),
                  _ToggleTile(
                    title: 'Push notifications',
                    subtitle:
                        'In-app / device alerts (requires backend integration for scheduled delivery).',
                    value: s.pushNotifications,
                    onChanged: (v) => appState.updateSettings(
                      s.copyWith(pushNotifications: v),
                    ),
                  ),
                  const Divider(),
                  _ToggleTile(
                    title: 'Email alerts',
                    subtitle:
                        'Send copies to your registered email (requires backend integration).',
                    value: s.emailAlerts,
                    onChanged: (v) =>
                        appState.updateSettings(s.copyWith(emailAlerts: v)),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Remind me before due date'),
                    subtitle: Text('${s.daysBeforeDue} days'),
                    trailing: DropdownButton<int>(
                      value: s.daysBeforeDue,
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1 day')),
                        DropdownMenuItem(value: 3, child: Text('3 days')),
                        DropdownMenuItem(value: 5, child: Text('5 days')),
                        DropdownMenuItem(value: 7, child: Text('7 days')),
                      ],
                      onChanged: (v) => appState.updateSettings(
                        s.copyWith(daysBeforeDue: v ?? 3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Appearance & privacy',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            InfoCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.brightness_6_outlined),
                    title: const Text('Theme'),
                    trailing: DropdownButton<ThemeMode>(
                      value: appState.themeMode,
                      items: const [
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text('System'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text('Light'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text('Dark'),
                        ),
                      ],
                      onChanged: (v) =>
                          appState.setThemeMode(v ?? ThemeMode.system),
                    ),
                  ),
                  const Divider(),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.privacy_tip_outlined),
                    title: Text('Privacy'),
                    subtitle: Text(
                      'Vehicle and profile data are stored locally on this device in demo mode. No credentials are sent to third parties.',
                    ),
                    isThreeLine: true,
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.data_usage_outlined),
                    title: const Text('Clear local notifications'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final ok = await showConfirmationDialog(
                        context: context,
                        title: 'Clear notifications?',
                        message:
                            'This removes all in-app notifications from this device.',
                        confirmLabel: 'Clear',
                        destructive: true,
                      );
                      if (ok == true && context.mounted) {
                        await appState.clearNotifications();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Notifications cleared.'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Help & support',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            InfoCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.public_outlined),
                    title: const Text('Official eChallan portal'),
                    subtitle: const Text(AppStrings.officialPortal),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => launchUrl(
                      Uri.parse(AppStrings.officialPortal),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.help_outline),
                    title: const Text('Help & support'),
                    subtitle: const Text(AppStrings.supportEmail),
                    onTap: () => launchUrl(
                      Uri(scheme: 'mailto', path: AppStrings.supportEmail),
                    ),
                  ),
                  const Divider(),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.info_outline),
                    title: Text('About TrafficFine Tracker'),
                    subtitle: Text(
                      'Version 1.0.0 · ${AppStrings.tagline}\n'
                      'Sample data mode: no authorized live challan provider is connected.',
                    ),
                    isThreeLine: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () async {
                final confirmed = await showConfirmationDialog(
                  context: context,
                  title: 'Log out?',
                  message: 'You will need to sign in again.',
                  confirmLabel: 'Log Out',
                  destructive: true,
                );
                if (confirmed == true && context.mounted) {
                  await appState.logout();
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Log Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.overdue,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
      ),
      value: value,
      activeThumbColor: AppColors.secondary,
      onChanged: onChanged,
    );
  }
}
