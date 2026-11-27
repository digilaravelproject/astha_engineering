import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/officers/presentation/bloc/officer_bloc.dart';
import 'package:astha_engineering/features/admin/officers/presentation/widgets/officer_avatar.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

class EditOfficerScreen extends StatefulWidget {
  final OfficerEntity? officer;

  const EditOfficerScreen({super.key, this.officer});

  @override
  State<EditOfficerScreen> createState() => _EditOfficerScreenState();
}

class _EditOfficerScreenState extends State<EditOfficerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _certificationController;
  String _selectedCountryCode = '+91';
  late bool _isActive;
  File? _pickedImage;

  @override
  void initState() {
    super.initState();
    final off = widget.officer;
    _nameController = TextEditingController(text: off?.name ?? '');
    _codeController = TextEditingController(text: off?.officerCode ?? '');
    _emailController = TextEditingController(text: off?.email ?? '');
    _phoneController = TextEditingController(text: off?.phone ?? '');
    _certificationController = TextEditingController(
      text: off?.certification ?? '',
    );
    _isActive = off?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _certificationController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await pickOfficerImageSheet(
      context,
      canRemove: _pickedImage != null,
      onRemove: () => setState(() => _pickedImage = null),
    );
    if (file != null && mounted) {
      setState(() => _pickedImage = file);
    }
  }

  void _saveChanges() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final current = widget.officer;
    if (current == null) return;

    final updated = current.copyWith(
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
          UpdateOfficerSubmitEvent(
            officer: updated,
            profileImage: _pickedImage,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OfficerBloc, OfficerState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == OfficerActionType.update,
      listener: (context, state) {
        if (state.actionStatus == OfficerActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Officer profile updated!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == OfficerActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to update officer.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isSubmitting &&
            state.actionType == OfficerActionType.update;

        return Scaffold(
          appBar: const CustomAppBar(title: 'Edit Officer'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: isLoading ? null : _pickPhoto,
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            OfficerAvatar(
                              officer: widget.officer,
                              localImage: _pickedImage,
                              radius: 40,
                              backgroundColor: AppColors.primaryContainer,
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_outlined,
                                size: 14,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Change Profile Photo',
                          style: TextStyles.labelMd.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    label: 'Officer Name',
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
                    label: 'Email Address',
                    hint: 'Enter official email address',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: InputValidators.validateEmail,
                  ),
                  const SizedBox(height: 16),
                  CountryCodePhoneField(
                    label: 'Phone Number',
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
                    text: 'Save Officer Profile',
                    icon: Icons.check,
                    isLoading: isLoading,
                    onPressed: _saveChanges,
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
