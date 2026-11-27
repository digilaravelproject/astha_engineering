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
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/customers/presentation/bloc/customer_bloc.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class EditCustomerScreen extends StatefulWidget {
  final CustomerEntity? customer;

  const EditCustomerScreen({super.key, this.customer});

  @override
  State<EditCustomerScreen> createState() => _EditCustomerScreenState();
}

class _EditCustomerScreenState extends State<EditCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _companyController;
  late final TextEditingController _contactController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _gstController;
  late final TextEditingController _addressController;
  late final TextEditingController _pincodeController;
  String _selectedCountryCode = '+91';
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _companyController = TextEditingController(text: c?.name ?? '');
    _contactController = TextEditingController(text: c?.contactPerson ?? '');
    _emailController = TextEditingController(text: c?.email ?? '');
    _phoneController = TextEditingController(text: c?.phone ?? '');
    _gstController = TextEditingController(text: c?.gstNumber ?? '');
    _addressController = TextEditingController(text: c?.address ?? '');
    _pincodeController = TextEditingController(text: c?.pincode ?? '');
    _isActive = c?.isActive ?? true;
  }

  @override
  void dispose() {
    _companyController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _gstController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  String? _validateOptionalGst(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return InputValidators.validateGst(trimmed);
  }

  String? _validateRequiredPincode(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Pincode is required';
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(trimmed)) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }

  void _saveChanges() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final current = widget.customer;
    if (current == null) return;

    final updated = current.copyWith(
      name: _companyController.text.trim(),
      contactPerson: _contactController.text.trim(),
      email: _emailController.text.trim(),
      phone: CountryCodePhoneField.formatWithCode(
        _selectedCountryCode,
        _phoneController.text,
      ),
      gstNumber: _gstController.text.trim().toUpperCase(),
      address: _addressController.text.trim(),
      pincode: _pincodeController.text.trim(),
      status: _isActive ? 'active' : 'inactive',
      isActive: _isActive,
    );

    context.read<CustomerBloc>().add(UpdateCustomerSubmitEvent(updated));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerBloc, CustomerState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == CustomerActionType.update,
      listener: (context, state) {
        if (state.actionStatus == CustomerActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Customer profile updated successfully!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == CustomerActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Failed to update customer.',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isSubmitting &&
            state.actionType == CustomerActionType.update;

        return Scaffold(
          appBar: const CustomAppBar(title: 'Edit Customer'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    label: 'Company Name',
                    hint: 'Enter company name',
                    controller: _companyController,
                    validator: (val) =>
                        InputValidators.validateRequired(val, 'Company name'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Contact Person Name',
                    hint: 'Enter contact person name',
                    controller: _contactController,
                    validator: (val) =>
                        InputValidators.validateRequired(val, 'Contact person'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Corporate Email',
                    hint: 'Enter corporate email address',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: InputValidators.validateEmail,
                  ),
                  const SizedBox(height: 16),
                  CountryCodePhoneField(
                    label: 'Phone Number',
                    hint: 'Enter phone number',
                    controller: _phoneController,
                    initialCountryCode: _selectedCountryCode,
                    onCountryChanged: (code) => _selectedCountryCode = code,
                    validator: InputValidators.validatePhone,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'GST Number',
                    hint: 'Enter 15-character GST number (optional)',
                    controller: _gstController,
                    isRequired: false,
                    validator: _validateOptionalGst,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Registered Billing Address',
                    hint: 'Enter registered billing address',
                    controller: _addressController,
                    maxLines: 3,
                    validator: (val) => InputValidators.validateRequired(
                      val,
                      'Billing address',
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Pincode',
                    hint: 'Enter 6-digit pincode',
                    controller: _pincodeController,
                    keyboardType: TextInputType.number,
                    validator: _validateRequiredPincode,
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
                    text: 'Update Customer Info',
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
