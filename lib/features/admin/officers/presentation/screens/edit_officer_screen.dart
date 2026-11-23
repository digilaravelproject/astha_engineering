import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';

class EditOfficerScreen extends StatefulWidget {
  final OfficerEntity? officer;

  const EditOfficerScreen({super.key, this.officer});

  @override
  State<EditOfficerScreen> createState() => _EditOfficerScreenState();
}

class _EditOfficerScreenState extends State<EditOfficerScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final off = widget.officer;
    _nameController = TextEditingController(text: off?.name ?? 'Rajesh Nair');
    _codeController = TextEditingController(text: off?.officerCode ?? 'AE-OFF-018');
    _emailController = TextEditingController(text: off?.email ?? 'rajesh.nair@asthaengineering.in');
    _phoneController = TextEditingController(text: off?.phone ?? '+91 98201 44120');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Edit Officer'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            CustomTextField(
              label: 'Officer Name',
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Officer Code',
              controller: _codeController,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Email Address',
              controller: _emailController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Phone Number',
              controller: _phoneController,
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Save Officer Profile',
              icon: Icons.check,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Officer profile updated!'),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
