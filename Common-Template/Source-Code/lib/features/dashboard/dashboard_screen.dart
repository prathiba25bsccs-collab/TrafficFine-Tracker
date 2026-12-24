import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/challan_filters.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../services/app_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final pending = appState.pendingChallans.length;
    final total = appState.totalPendingFine;
    final name = appState.profile.fullName.isNotEmpty
        ? appState.profile.fullName.split(' ').first
        : 'Driver';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hello, $name 👋',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Stay Updated. Stay Fine-Free.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              color: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pending fine amount',
                      style: TextStyle(color: Color(0xFFB9CCE3), fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Formatters.currency(total),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      label: 'Quick Check Challan',
                      icon: Icons.search,
                      backgroundColor: AppColors.secondary,
                      onPressed: () => context.go('/check-challans'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.directions_car_outlined,
                    label: 'Vehicles',
                    value: '${appState.vehicles.length}',
                    color: AppColors.secondary,
                    onTap: () => context.go('/vehicles'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _StatCard(
                    icon: Icons.receipt_long_outlined,
                    label: 'Pending',
                    value: '$pending',
                    color: AppColors.pending,
                    onTap: () => context.go('/history'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionHeader(
              title: 'Recently issued challans',
              action: 'View history',
              onAction: () => context.push('/history'),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (appState.recentChallans.isEmpty)
              const EmptyState(
                icon: Icons.verified_user_outlined,
                title: 'No challans yet',
                message: 'Check a vehicle to see any recorded challans.',
              )
            else
              ...appState.recentChallans.take(3).map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: InfoCard(
                        onTap: () => context.push('/challan/${c.id}'),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${c.vehicleNumber} · ${c.violationCategory}',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${c.id} · ${Formatters.date(c.violationDate)}',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  StatusBadge(
                                    status: ChallanFilters.effectiveStatus(c),
                                    compact: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              Formatters.currency(c.fineAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: AppSpacing.md),
            _SectionHeader(
              title: 'My vehicles',
              action: 'Manage',
              onAction: () => context.go('/vehicles'),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (appState.vehicles.isEmpty)
              const InfoCard(
                child: Text(
                  'No registered vehicles yet. Add one to track its challans.',
                ),
              )
            else
              SizedBox(
                height: 66,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: appState.vehicles.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final v = appState.vehicles[i];
                    return ActionChip(
                      avatar: const Icon(
                        Icons.directions_car_outlined,
                        size: 18,
                      ),
                      label: Text(v.displayName),
                      onPressed: () => context.go(
                        '/challan-results?vehicle=${Uri.encodeComponent(v.registrationNumber)}',
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            _SectionHeader(
              title: 'Recent notifications',
              action: 'See all',
              onAction: () => context.go('/notifications'),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (appState.notifications.isEmpty)
              const InfoCard(
                child: Text('You are all caught up. No notifications yet.'),
              )
            else
              ...appState.notifications.take(3).map(
                    (n) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: InfoCard(
                        onTap: () async {
                          await appState.markNotificationRead(n.id);
                          if (n.relatedChallanId != null && context.mounted) {
                            context.push('/challan/${n.relatedChallanId}');
                          } else if (context.mounted) {
                            context.go('/notifications');
                          }
                        },
                        child: Row(
                          children: [
                            Icon(
                              n.isRead
                                  ? Icons.notifications_none
                                  : Icons.notifications_active,
                              color: n.isRead
                                  ? AppColors.textSecondary
                                  : AppColors.secondary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    n.title,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    n.message,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.mockDataNotice,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        TextButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }
}
