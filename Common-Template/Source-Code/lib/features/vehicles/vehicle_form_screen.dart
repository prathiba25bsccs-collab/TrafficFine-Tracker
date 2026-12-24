import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_inputs.dart';
import '../../core/widgets/feedback_widgets.dart';
import '../../models/vehicle.dart';
import '../../services/app_state.dart';

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, this.vehicleId});

  final String? vehicleId;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _nickname = TextEditingController();
  String _type = 'Car';
  bool _saving = false;
  String? _error;

  static const _types = [
    'Car',
    'Two Wheeler',
    'Three Wheeler',
    'Commercial Vehicle',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.vehicleId != null) {
      final existing = context.read<AppState>().vehicles.firstWhere(
            (v) => v.id == widget.vehicleId,
            orElse: () => const Vehicle(
                id: '', registrationNumber: '', vehicleType: 'Car'),
          );
      _number.text = existing.registrationNumber;
      _nickname.text = existing.nickname ?? '';
      _type = existing.vehicleType;
    }
  }

  @override
  void dispose() {
    _number.dispose();
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final state = context.read<AppState>();
    final normalized = Validators.normalizeVehicleNumber(_number.text);
    final isEdit = widget.vehicleId != null;
    final String? error;

    if (isEdit) {
      final duplicate = state.vehicles.any(
        (v) =>
            v.id != widget.vehicleId &&
            v.registrationNumber.toUpperCase().replaceAll(' ', '') ==
                normalized.replaceAll(' ', ''),
      );
      error = duplicate ? 'This vehicle is already registered.' : null;
      if (error == null) {
        await state.updateVehicle(
          Vehicle(
            id: widget.vehicleId!,
            registrationNumber: normalized,
            vehicleType: _type,
            nickname:
                _nickname.text.trim().isEmpty ? null : _nickname.text.trim(),
          ),
        );
      }
    } else {
      error = await state.addVehicle(
        Vehicle(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          registrationNumber: normalized,
          vehicleType: _type,
          nickname:
              _nickname.text.trim().isEmpty ? null : _nickname.text.trim(),
        ),
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEdit ? 'Vehicle updated.' : 'Vehicle added.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.vehicleId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Vehicle' : 'Add Vehicle')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                ErrorMessage(message: _error!),
                const SizedBox(height: AppSpacing.md),
              ],
              VehicleNumberField(
                controller: _number,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Vehicle type'),
                items: _types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v ?? 'Car'),
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Vehicle type'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _nickname,
                label: 'Nickname (optional)',
                hint: 'e.g., Family Car',
                prefixIcon: Icons.label_outline,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: isEdit ? 'Save Changes' : 'Add Vehicle',
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
