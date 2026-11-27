import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/officers/presentation/bloc/officer_bloc.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

class AddInspectionOfficerScreen extends StatefulWidget {
  const AddInspectionOfficerScreen({super.key});

  @override
  State<AddInspectionOfficerScreen> createState() =>
      _AddInspectionOfficerScreenState();
}

class _AddInspectionOfficerScreenState
    extends State<AddInspectionOfficerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _certificationController = TextEditingController();
  String _selectedCountryCode = '+91';
  bool _isActive = true;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _certificationController.dispose();
    super.dispose();
  }

  void _saveOfficer() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final newOfficer = OfficerEntity(
      id: '',
      name: _nameController.text.trim(),
      officerCode: _codeController.text.trim(),
      email: _emailController.text.trim(),
      phone: CountryCodePhoneField.formatWithCode(
        _selectedCountryCode,
        _phoneController.text,
      ),
      certification: _certificationController.text.trim(),
      role: UserRole.inspectionOfficer,
      status: _isActive ? 'active' : 'inactive',
      isActive: _isActive,
    );

    context.read<OfficerBloc>().add(
          CreateOfficerSubmitEvent(officer: newOfficer),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OfficerBloc, OfficerState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == OfficerActionType.create,
      listener: (context, state) {
        if (state.actionStatus == OfficerActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ??
                    'Field Inspection Officer onboarded successfully!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == OfficerActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to add officer.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isSubmitting &&
            state.actionType == OfficerActionType.create;

        return Scaffold(
          appBar: const CustomAppBar(title: 'Add Inspection Officer'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    label: 'Officer Full Name',
                    hint: 'Enter officer full name',
                    controller: _nameController,
                    validator: (val) =>
                        InputValidators.validateRequired(val, 'Officer name'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Badge / Employee Code',
                    hint: 'Enter badge / employee code',
                    controller: _codeController,
                    validator: (val) =>
                        InputValidators.validateRequired(val, 'Employee code'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Official Email ID',
                    hint: 'Enter official email address',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: InputValidators.validateEmail,
                  ),
                  const SizedBox(height: 16),
                  CountryCodePhoneField(
                    label: 'Mobile Number',
                    hint: 'Enter mobile number',
                    controller: _phoneController,
                    initialCountryCode: _selectedCountryCode,
                    onCountryChanged: (code) => _selectedCountryCode = code,
                    validator: InputValidators.validatePhone,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Certification',
                    hint: 'Enter certification details (optional)',
                    controller: _certificationController,
                  ),
                  const SizedBox(height: 16),
                  CustomDropdownField<bool>(
                    label: 'Status',
                    value: _isActive,
                    isRequired: true,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Active')),
                      DropdownMenuItem(value: false, child: Text('Inactive')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _isActive = val);
                    },
                  ),
                  const SizedBox(height: 28),
                  CustomButton(
                    text: 'Onboard Officer',
                    icon: Icons.person_add_alt_1,
                    isLoading: isLoading,
                    onPressed: _saveOfficer,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
