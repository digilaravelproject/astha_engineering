import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class AddInspectionOfficerScreen extends StatefulWidget {
  const AddInspectionOfficerScreen({super.key});

  @override
  State<AddInspectionOfficerScreen> createState() => _AddInspectionOfficerScreenState();
}

class _AddInspectionOfficerScreenState extends State<AddInspectionOfficerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController(text: 'AE-OFF-0${DateTime.now().millisecondsSinceEpoch % 100}');
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _saveOfficer() {
    if (_formKey.currentState?.validate() ?? false) {
      final newOfficer = OfficerEntity(
        id: 'OFF-${DateTime.now().millisecondsSinceEpoch % 1000}',
        name: _nameController.text.trim(),
        officerCode: _codeController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        activeInspectionsCount: 0,
        completedCount: 0,
      );

      context.read<AdminBloc>().add(CreateOfficerEvent(newOfficer));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Field Inspection Officer onboarded successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                hint: 'e.g., Rajesh Nair',
                controller: _nameController,
                validator: (val) => InputValidators.validateRequired(val, 'Officer name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Badge / Employee Code',
                controller: _codeController,
                validator: (val) => InputValidators.validateRequired(val, 'Code'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Official Email ID',
                hint: 'e.g., rajesh.nair@asthaengineering.in',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: InputValidators.validateEmail,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Mobile Number',
                hint: 'e.g., +91 98201 44120',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: InputValidators.validatePhone,
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Onboard Officer',
                icon: Icons.person_add_alt_1,
                onPressed: _saveOfficer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
