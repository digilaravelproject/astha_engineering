import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';

class EditSiteScreen extends StatefulWidget {
  final SiteEntity? site;

  const EditSiteScreen({super.key, this.site});

  @override
  State<EditSiteScreen> createState() => _EditSiteScreenState();
}

class _EditSiteScreenState extends State<EditSiteScreen> {
  late final TextEditingController _siteNameController;
  late final TextEditingController _customerController;
  late final TextEditingController _stateController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    final s = widget.site;
    _siteNameController = TextEditingController(text: s?.name ?? 'Jamshedpur Plant B');
    _customerController = TextEditingController(text: s?.customerName ?? 'Tata Steel Systems');
    _stateController = TextEditingController(text: s?.state ?? 'Jharkhand');
    _addressController = TextEditingController(text: s?.address ?? 'Sector 3 Industrial Estate, Jamshedpur');
  }

  @override
  void dispose() {
    _siteNameController.dispose();
    _customerController.dispose();
    _stateController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Edit Site'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            CustomTextField(
              label: 'Site / Plant Name',
              controller: _siteNameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Customer Name',
              controller: _customerController,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'State / Region',
              controller: _stateController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Address',
              controller: _addressController,
              maxLines: 3,
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Save Changes',
              icon: Icons.check,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Site details updated successfully!'),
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
