import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/challan_filters.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../core/widgets/info_card.dart';
import '../../models/challan.dart';
import '../../services/app_state.dart';

class ChallanResultsScreen extends StatefulWidget {
  const ChallanResultsScreen({super.key, required this.vehicleNumber});

  final String vehicleNumber;

  @override
  State<ChallanResultsScreen> createState() => _ChallanResultsScreenState();
}

class _ChallanResultsScreenState extends State<ChallanResultsScreen> {
  ChallanFilter _filter = ChallanFilter.all;
  ChallanSort _sort = ChallanSort.latest;
  bool _loading = true;
  String? _error;
  List<Challan> _results = [];
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.vehicleNumber;
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await context.read<AppState>().searchChallans(
            widget.vehicleNumber,
          );
      if (!mounted) return;
      setState(() => _results = results);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'Unable to load challan records. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Challan> get _visible =>
      ChallanFilters.apply(source: _results, filter: _filter, sort: _sort);

  double get _pendingTotal => _results
      .where(ChallanFilters.isUnpaid)
      .fold(0.0, (sum, c) => sum + c.fineAmount);

  void _resetFilters() => setState(() {
        _filter = ChallanFilter.all;
        _sort = ChallanSort.latest;
      });

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vehicleNumber),
        actions: [
          IconButton(
            tooltip: 'Payment history',
            icon: const Icon(Icons.history_outlined),
            onPressed: () => context.push('/history'),
          ),
        ],
      ),
      body: _loading
          ? const LoadingIndicator(message: 'Fetching challan records...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    ErrorMessage(message: _error!, onRetry: _load),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Card(
                    color: AppColors.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total pending fine amount',
                            style: TextStyle(
                              color: Color(0xFFB9CCE3),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.currency(_pendingTotal),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_results.length} challan${_results.length == 1 ? '' : 's'} found · ${AppStrings.sourceLabel}',
                            style: const TextStyle(
                              color: Color(0xFFB9CCE3),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Filter & sort toolbar
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: _filter == ChallanFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = ChallanFilter.all),
                      ),
                      _FilterChip(
                        label: 'Pending',
                        selected: _filter == ChallanFilter.pending,
                        onSelected: (_) =>
                            setState(() => _filter = ChallanFilter.pending),
                      ),
                      _FilterChip(
                        label: 'Paid',
                        selected: _filter == ChallanFilter.paid,
                        onSelected: (_) =>
                            setState(() => _filter = ChallanFilter.paid),
                      ),
                      _FilterChip(
                        label: 'Overdue',
                        selected: _filter == ChallanFilter.overdue,
                        onSelected: (_) =>
                            setState(() => _filter = ChallanFilter.overdue),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<ChallanSort>(
                          initialValue: _sort,
                          decoration: const InputDecoration(
                            labelText: 'Sort by',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            isDense: true,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: ChallanSort.latest,
                              child: Text('Latest first'),
                            ),
                            DropdownMenuItem(
                              value: ChallanSort.oldest,
                              child: Text('Oldest first'),
                            ),
                            DropdownMenuItem(
                              value: ChallanSort.highestFine,
                              child: Text('Highest fine'),
                            ),
                            DropdownMenuItem(
                              value: ChallanSort.lowestFine,
                              child: Text('Lowest fine'),
                            ),
                            DropdownMenuItem(
                              value: ChallanSort.nearestDue,
                              child: Text('Nearest due date'),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _sort = v ?? ChallanSort.latest),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      TextButton(
                        onPressed: _resetFilters,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (visible.isEmpty)
                    EmptyState(
                      icon: _results.isEmpty
                          ? Icons.verified_user_outlined
                          : Icons.filter_alt_off_outlined,
                      title: _results.isEmpty
                          ? 'No challans found'
                          : 'No matching challans',
                      message: _results.isEmpty
                          ? 'No challan records are available for ${widget.vehicleNumber}.'
                          : 'Try a different filter or reset filters.',
                      actionLabel:
                          _results.isEmpty ? 'Search Again' : 'Reset Filters',
                      onAction: _results.isEmpty
                          ? () {
                              context.pop();
                              context.push('/check-challans');
                            }
                          : _resetFilters,
                    )
                  else
                    ...visible.map((c) => _ChallanCard(challan: c)),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: 'Search Another Vehicle',
                    icon: Icons.refresh,
                    onPressed: () {
                      final number = Validators.normalizeVehicleNumber(
                        _searchController.text,
                      );
                      if (Validators.vehicleNumber(number) == null) {
                        context.go('/check-challans');
                      } else {
                        context.go('/check-challans');
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AppStrings.mockDataNotice,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: AppColors.secondary.withValues(alpha: 0.18),
      checkmarkColor: AppColors.primary,
    );
  }
}

class _ChallanCard extends StatelessWidget {
  const _ChallanCard({required this.challan});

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    challan.id,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusBadge(status: status, compact: true),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              challan.offenseDescription,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _Meta(
                  Icons.calendar_today_outlined,
                  'Violation: ${Formatters.date(challan.violationDate)}',
                ),
                _Meta(
                  Icons.event_outlined,
                  'Due: ${Formatters.date(challan.dueDate)}',
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Formatters.currency(challan.fineAmount),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/challan/${challan.id}'),
                  child: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
