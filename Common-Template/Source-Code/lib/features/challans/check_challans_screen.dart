import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_inputs.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../services/app_state.dart';

class CheckChallansScreen extends StatefulWidget {
  const CheckChallansScreen({super.key});

  @override
  State<CheckChallansScreen> createState() => _CheckChallansScreenState();
}

class _CheckChallansScreenState extends State<CheckChallansScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final number = _controller.text.trim();
      await context.read<AppState>().searchChallans(number);
      if (!mounted) return;
      context.push('/challan-results?vehicle=${Uri.encodeComponent(number)}');
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'Unable to fetch challans right now. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Check Challans')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 44,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Find challans for a vehicle',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Enter the registration number exactly as printed on the RC (e.g., TN 09 AB 1234).',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      VehicleNumberField(
                        controller: _controller,
                        onFieldSubmitted: (_) => _search(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_error != null) ...[
                        ErrorMessage(message: _error!, onRetry: _search),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      PrimaryButton(
                        label: 'Search Challans',
                        icon: Icons.search,
                        isLoading: _loading,
                        onPressed: _search,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Your registered vehicles',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (appState.vehicles.isEmpty)
                const Text(
                  'No vehicles saved yet. Add vehicles in My Vehicles for quick access.',
                )
              else
                ...appState.vehicles.map(
                  (v) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.directions_car_outlined,
                      color: AppColors.secondary,
                    ),
                    title: Text(v.registrationNumber),
                    subtitle: Text(v.displayName),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      _controller.text = v.registrationNumber;
                      _search();
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '${AppStrings.mockDataNotice} Payments are made only on the official eChallan Parivahan portal.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
