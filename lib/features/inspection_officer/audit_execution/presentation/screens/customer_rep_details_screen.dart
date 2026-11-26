import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerRepDetailsScreen extends StatefulWidget {
  const CustomerRepDetailsScreen({super.key});

  @override
  State<CustomerRepDetailsScreen> createState() => _CustomerRepDetailsScreenState();
}

class _CustomerRepDetailsScreenState extends State<CustomerRepDetailsScreen> {
  final _repNameController = TextEditingController(text: 'Anand Sharma');
  final _designationController = TextEditingController(text: 'Plant Maintenance Lead');
  final _repPhoneController = TextEditingController(text: '+91 98221 00456');

  @override
  void dispose() {
    _repNameController.dispose();
    _designationController.dispose();
    _repPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Customer Representative Verification',
        subtitle: 'Step 5 of 5 • Witness Details',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            CustomTextField(
              label: 'Plant Witness / Representative Name',
              controller: _repNameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Official Designation',
              controller: _designationController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Mobile Contact Number',
              controller: _repPhoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Proceed to Digital Signature',
              icon: Icons.draw,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.officerDigitalSignature),
            ),
          ],
        ),
      ),
    );
  }
}
