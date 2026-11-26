import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class AddSiteScreen extends StatefulWidget {
  const AddSiteScreen({super.key});

  @override
  State<AddSiteScreen> createState() => _AddSiteScreenState();
}

class _AddSiteScreenState extends State<AddSiteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _siteNameController = TextEditingController();
  final _addressController = TextEditingController();

  final List<String> _customers = [
    'Tata Steel Systems',
    'Bharat Heavy Electricals Ltd (BHEL)',
    'Jindal Steel & Power',
    'Larsen & Toubro Heavy Eng',
  ];

  final List<String> _states = [
    'Maharashtra',
    'Jharkhand',
    'Uttarakhand',
    'Odisha',
    'Gujarat',
    'Tamil Nadu',
    'Karnataka',
    'West Bengal',
    'Chhattisgarh',
  ];

  late String _selectedCustomer;
  late String _selectedState;

  @override
  void initState() {
    super.initState();
    _selectedCustomer = _customers.first;
    _selectedState = _states.first;
  }

  @override
  void dispose() {
    _siteNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveSite() {
    if (_formKey.currentState?.validate() ?? false) {
      final newSite = SiteEntity(
        id: 'SITE-${DateTime.now().millisecondsSinceEpoch % 1000}',
        name: _siteNameController.text.trim(),
        customerId: 'CUST-001',
        customerName: _selectedCustomer,
        address: _addressController.text.trim(),
        state: _selectedState,
        totalEquipment: 0,
      );

      context.read<AdminBloc>().add(CreateSiteEvent(newSite));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Site registered successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add New Site'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Site / Plant Name',
                hint: 'e.g., Pune Chakan Unit 3',
                controller: _siteNameController,
                validator: (val) => InputValidators.validateRequired(val, 'Site name'),
              ),
              const SizedBox(height: 16),
              CustomDropdownField<String>(
                label: 'Customer Entity',
                value: _selectedCustomer,
                prefixIcon: Icons.business_outlined,
                items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCustomer = val);
                },
              ),
              const SizedBox(height: 16),
              CustomDropdownField<String>(
                label: 'State / Region',
                value: _selectedState,
                prefixIcon: Icons.location_on_outlined,
                items: _states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedState = val);
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Full Plant Address',
                hint: 'Enter full factory / site address...',
                controller: _addressController,
                maxLines: 3,
                validator: (val) => InputValidators.validateRequired(val, 'Address'),
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Save Site',
                icon: Icons.add_location_alt_outlined,
                onPressed: _saveSite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
