import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/challan_filters.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../models/challan.dart';
import '../../services/app_state.dart';
import '../../services/payment_status_service.dart';
import '../../services/secure_links.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.challanId});

  final String challanId;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _error;
  bool _launching = false;

  Future<void> _openOfficialPortal(String rawUrl) async {
    if (!SecureLinks.isOfficialPaymentUrl(rawUrl)) {
      setState(() => _error = SecureLinks.validateOfficialPaymentUrl(rawUrl));
      return;
    }
    final uri = Uri.parse(rawUrl.trim());

    setState(() {
      _launching = true;
      _error = null;
    });
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        setState(() => _error = 'Could not open the official payment website.');
      } else if (mounted) {
        final state = context.read<AppState>();
        final current = state.getChallanById(widget.challanId);
        if (current != null &&
            PaymentStatusService.canTransition(
              current.status,
              PaymentStatusService.onPaymentLinkOpened(current),
            )) {
          await state.markPaymentInitiated(widget.challanId);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Opened official portal. Status updates only after verified confirmation.',
              ),
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not open the official payment website.');
      }
    } finally {
      if (mounted) setState(() => _launching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final challan = appState.getChallanById(widget.challanId);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: challan == null
          ? const EmptyState(
              icon: Icons.error_outline,
              title: 'Challan not found',
              message: 'This challan is no longer available in local records.',
            )
          : SingleChildScrollView(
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
                          const Text(
                            'Total payable amount',
                            style: TextStyle(
                              color: Color(0xFFB9CCE3),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.currency(challan.fineAmount),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Row('Challan ID', challan.id),
                        _Row('Vehicle registration', challan.vehicleNumber),
                        _Row('Offense', challan.offenseDescription),
                        _Row('Issuing authority', challan.issuingAuthority),
                        _Row(
                          'Current status',
                          ChallanFilters.effectiveStatus(challan).label,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.security_outlined,
                          color: AppColors.secondary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Payments are completed only on the official ${AppStrings.officialPortal} website. '
                            'This app does not process payments and never marks a challan paid just because you opened a link.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    ErrorMessage(message: _error!),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  if (challan.officialPaymentUrl != null &&
                      challan.officialPaymentUrl!.isNotEmpty)
                    PrimaryButton(
                      label: 'Proceed to Official Payment',
                      icon: Icons.open_in_new,
                      isLoading: _launching,
                      onPressed: () =>
                          _openOfficialPortal(challan.officialPaymentUrl!),
                    )
                  else
                    const InfoMessage(
                      message:
                          'No verified official payment URL is available for this challan.',
                    ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Payment status tracking',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'After completing or checking your payment on the official portal, record the verified status below. '
                    'These actions are logged in your payment history and notifications.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await appState.markVerificationRequired(challan.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Status: Payment verification required.',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Verification Required'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final confirmed = await showConfirmationDialog(
                        context: context,
                        title: 'Confirm verified payment?',
                        message:
                            'Only confirm if the official portal shows this challan as paid. The app will not verify payments automatically.',
                        confirmLabel: 'Mark Paid',
                      );
                      if (confirmed == true && context.mounted) {
                        await appState.markChallanPaid(challan.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Payment status updated to Paid.'),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Confirmed Paid on Official Portal'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Back'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
