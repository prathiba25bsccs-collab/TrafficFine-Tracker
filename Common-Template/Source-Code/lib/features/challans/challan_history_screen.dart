import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/challan_filters.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../models/challan.dart';
import '../../services/app_state.dart';

class ChallanHistoryScreen extends StatefulWidget {
  const ChallanHistoryScreen({super.key});

  @override
  State<ChallanHistoryScreen> createState() => _ChallanHistoryScreenState();
}

class _ChallanHistoryScreenState extends State<ChallanHistoryScreen> {
  bool _paidOnly = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final records = appState.challans.where((c) {
      final status = ChallanFilters.effectiveStatus(c);
      return _paidOnly
          ? status == ChallanStatus.paid
          : status != ChallanStatus.paid;
    }).toList()
      ..sort((a, b) => b.violationDate.compareTo(a.violationDate));

    return Scaffold(
      appBar: AppBar(title: const Text('Challan History')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: FilterChip(
                    label: const Text('Unpaid / Pending'),
                    selected: !_paidOnly,
                    onSelected: (_) => setState(() => _paidOnly = false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilterChip(
                    label: const Text('Paid'),
                    selected: _paidOnly,
                    onSelected: (_) => setState(() => _paidOnly = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (records.isEmpty)
              EmptyState(
                icon: Icons.receipt_long_outlined,
                title: _paidOnly ? 'No paid challans' : 'No unpaid challans',
                message: _paidOnly
                    ? 'Payment records will appear here once verified.'
                    : 'You have no pending or overdue challans.',
                actionLabel: 'Check Challans',
                onAction: () => context.push('/check-challans'),
              )
            else
              ...records.map((c) => _HistoryRow(challan: c)),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.challan});

  final Challan challan;

  @override
  Widget build(BuildContext context) {
    final status = ChallanFilters.effectiveStatus(challan);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InfoCard(
        onTap: () => context.push('/challan/${challan.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${challan.id} · ${challan.vehicleNumber}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusBadge(status: status, compact: true),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              challan.offenseDescription,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Violation: ${Formatters.date(challan.violationDate)}'
                  '${challan.paymentDate != null ? ' · Paid: ${Formatters.date(challan.paymentDate!)}' : ''}',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
                Text(
                  Formatters.currency(challan.fineAmount),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
