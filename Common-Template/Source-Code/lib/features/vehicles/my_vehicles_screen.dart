import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../models/vehicle.dart';
import '../../services/app_state.dart';

class MyVehiclesScreen extends StatelessWidget {
  const MyVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Vehicles')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/vehicles/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Vehicle'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Manage vehicles you want to monitor for traffic challans.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            if (appState.vehicles.isEmpty)
              Builder(
                builder: (ctx) => EmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'No vehicles registered',
                  message:
                      'Add your first vehicle to start checking and tracking challans.',
                  actionLabel: 'Add Vehicle',
                  onAction: () => ctx.push('/vehicles/add'),
                ),
              )
            else
              ...appState.vehicles.map((v) => _VehicleTile(vehicle: v)),
          ],
        ),
      ),
    );
  }
}

class _VehicleTile extends StatelessWidget {
  const _VehicleTile({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final challanCount =
        appState.challansForVehicle(vehicle.registrationNumber).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InfoCard(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.directions_car,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.registrationNumber,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${vehicle.vehicleType}${vehicle.nickname != null ? ' · ${vehicle.nickname}' : ''}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$challanCount recorded challan${challanCount == 1 ? '' : 's'}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                switch (value) {
                  case 'check':
                    context.go(
                      '/challan-results?vehicle=${Uri.encodeComponent(vehicle.registrationNumber)}',
                    );
                    break;
                  case 'edit':
                    context.push('/vehicles/edit/${vehicle.id}');
                    break;
                  case 'delete':
                    final confirmed = await showConfirmationDialog(
                      context: context,
                      title: 'Remove vehicle?',
                      message:
                          'Remove ${vehicle.registrationNumber} from your tracked vehicles?',
                      confirmLabel: 'Remove',
                      destructive: true,
                    );
                    if (confirmed == true && context.mounted) {
                      await appState.removeVehicle(vehicle.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Vehicle removed.')),
                        );
                      }
                    }
                    break;
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'check', child: Text('Check challans')),
                PopupMenuItem(value: 'edit', child: Text('Edit details')),
                PopupMenuItem(value: 'delete', child: Text('Remove vehicle')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
