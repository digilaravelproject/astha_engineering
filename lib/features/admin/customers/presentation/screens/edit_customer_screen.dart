import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';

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

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _companyController = TextEditingController(text: c?.name ?? 'Tata Steel Systems');
    _contactController = TextEditingController(text: c?.contactPerson ?? 'Suresh Kulkarni');
    _emailController = TextEditingController(text: c?.email ?? 'suresh.kulkarni@tatasteel.com');
    _phoneController = TextEditingController(text: c?.phone ?? '+91 98201 44120');
    _gstController = TextEditingController(text: c?.gstNumber ?? '27AABCU9603R1ZM');
    _addressController = TextEditingController(text: c?.address ?? 'Plot 4, Industrial Growth Center, Jamshedpur');
  }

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

  @override
  Widget build(BuildContext context) {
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
                controller: _companyController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Contact Person Name',
                controller: _contactController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Corporate Email',
                controller: _emailController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Phone Number',
                controller: _phoneController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'GST Number',
                controller: _gstController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Address',
                controller: _addressController,
                maxLines: 3,
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Update Customer Info',
                icon: Icons.check,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Customer profile updated successfully!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
