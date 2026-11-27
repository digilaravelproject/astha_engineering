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

class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+91';
  final _gstController = TextEditingController();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  bool _isActive = true;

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

  void _saveCustomer() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final newCustomer = CustomerEntity(
      id: '',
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

    context.read<CustomerBloc>().add(CreateCustomerSubmitEvent(newCustomer));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerBloc, CustomerState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == CustomerActionType.create,
      listener: (context, state) {
        if (state.actionStatus == CustomerActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Customer registered successfully!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == CustomerActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to add customer.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.isSubmitting &&
            state.actionType == CustomerActionType.create;

        return Scaffold(
          appBar: const CustomAppBar(title: 'Add New Customer'),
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
                    text: 'Save Customer',
                    icon: Icons.save_outlined,
                    isLoading: isLoading,
                    onPressed: _saveCustomer,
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
