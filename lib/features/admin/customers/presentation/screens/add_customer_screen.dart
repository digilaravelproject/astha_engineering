import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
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
  final _gstController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void dispose() {
    _companyController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _gstController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveCustomer() {
    if (_formKey.currentState?.validate() ?? false) {
      final newCustomer = CustomerEntity(
        id: 'CUST-${DateTime.now().millisecondsSinceEpoch % 1000}',
        name: _companyController.text.trim(),
        contactPerson: _contactController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        gstNumber: _gstController.text.trim(),
        address: _addressController.text.trim(),
        totalSites: 1,
        totalEquipment: 0,
      );

      context.read<AdminBloc>().add(CreateCustomerEvent(newCustomer));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Customer registered successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                hint: 'e.g., Bharat Forge Limited',
                controller: _companyController,
                validator: (val) => InputValidators.validateRequired(val, 'Company name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Contact Person Name',
                hint: 'e.g., Ramesh Deshmukh',
                controller: _contactController,
                validator: (val) => InputValidators.validateRequired(val, 'Contact person'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Corporate Email',
                hint: 'e.g., ramesh.d@bharatforge.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: InputValidators.validateEmail,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Phone Number',
                hint: 'e.g., +91 98220 12345',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: InputValidators.validatePhone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'GST Number',
                hint: 'e.g., 27AAACB2234P1ZM',
                controller: _gstController,
                validator: InputValidators.validateGst,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Registered Office Address',
                hint: 'Full physical industrial address...',
                controller: _addressController,
                maxLines: 3,
                validator: (val) => InputValidators.validateRequired(val, 'Address'),
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Save Customer',
                icon: Icons.save_outlined,
                onPressed: _saveCustomer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
