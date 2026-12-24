import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/challan_filters.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../models/challan.dart';
import '../../services/app_state.dart';

class ChallanDetailsScreen extends StatelessWidget {
  const ChallanDetailsScreen({super.key, required this.challanId});

  final String challanId;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final challan = appState.getChallanById(challanId);

    return Scaffold(
      appBar: AppBar(title: const Text('Challan Details')),
      body: challan == null
          ? const EmptyState(
              icon: Icons.search_off_outlined,
              title: 'Challan not found',
              message: 'This challan is no longer available in local records.',
            )
          : _DetailsBody(challan: challan),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({required this.challan});

  final Challan challan;

  @override
  Widget build(BuildContext context) {
    final status = ChallanFilters.effectiveStatus(challan);
    final rows = <(String, String)>[
      ('Challan reference', challan.id),
      ('Vehicle registration', challan.vehicleNumber),
      ('Violation category', challan.violationCategory),
      ('Offense description', challan.offenseDescription),
      (
        'Violation date & time',
        '${Formatters.date(challan.violationDate)}${challan.violationTime != null ? ' · ${challan.violationTime}' : ''}',
      ),
      ('Violation location', challan.violationLocation),
      ('Fine amount', Formatters.currency(challan.fineAmount)),
      ('Payment due date', Formatters.date(challan.dueDate)),
      ('Issuing authority', challan.issuingAuthority),
      ('Payment status', status.label),
      if (challan.paymentDate != null)
        ('Payment date', Formatters.date(challan.paymentDate!)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: AppColors.primary,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total payable',
                        style: TextStyle(
                          color: Color(0xFFB9CCE3),
                          fontSize: 13,
                        ),
                      ),
                      StatusBadge(status: status, compact: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    Formatters.currency(challan.fineAmount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Due ${Formatters.date(challan.dueDate)}',
                    style: const TextStyle(
                      color: Color(0xFFB9CCE3),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InfoCard(
            child: Column(
              children: rows
                  .map(
                    (r) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              r.$1,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            flex: 3,
                            child: Text(
                              r.$2,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (status != ChallanStatus.paid &&
              challan.officialPaymentUrl != null &&
              challan.officialPaymentUrl!.isNotEmpty)
            PrimaryButton(
              label: 'Pay Now',
              icon: Icons.payment_outlined,
              onPressed: () => context.push('/challan/${challan.id}/pay'),
            ),
          const SizedBox(height: AppSpacing.sm),
          SecondaryButton(
            label: 'Back',
            icon: Icons.arrow_back,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
