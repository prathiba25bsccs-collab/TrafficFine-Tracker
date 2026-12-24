import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../models/app_notification.dart';
import '../../services/app_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final items = appState.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => appState.markAllNotificationsRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_outlined,
              title: 'No notifications',
              message:
                  'New challan alerts and due-date reminders will appear here.',
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (appState.isUsingMockData)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        'In-app demo notifications. Push/email delivery requires a backend integration.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ...items.map((n) => _NotificationCard(notification: n)),
                ],
              ),
            ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final icon = switch (notification.type) {
      NotificationType.newChallan => Icons.new_releases_outlined,
      NotificationType.dueSoon => Icons.event_note_outlined,
      NotificationType.overdue => Icons.warning_amber_outlined,
      NotificationType.paymentSuccess => Icons.check_circle_outline,
      NotificationType.paymentUpdate => Icons.payments_outlined,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InfoCard(
        color: notification.isRead
            ? null
            : AppColors.secondary.withValues(alpha: 0.06),
        onTap: () async {
          if (!notification.isRead) {
            await appState.markNotificationRead(notification.id);
          }
          if (notification.relatedChallanId != null && context.mounted) {
            context.push('/challan/${notification.relatedChallanId}');
          }
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: notification.isRead
                  ? AppColors.textSecondary
                  : AppColors.secondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: notification.isRead
                                        ? FontWeight.w500
                                        : FontWeight.w700,
                                  ),
                        ),
                      ),
                      if (!notification.isRead)
                        const Icon(
                          Icons.circle,
                          size: 8,
                          color: AppColors.secondary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${Formatters.dateTime(notification.createdAt)}'
                    '${notification.relatedVehicleNumber != null ? ' · ${notification.relatedVehicleNumber}' : ''}'
                    '${notification.relatedChallanId != null ? ' · ${notification.relatedChallanId}' : ''}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 11),
                  ),
                  if (!notification.isRead)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            appState.markNotificationRead(notification.id),
                        child: const Text('Mark as read'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
