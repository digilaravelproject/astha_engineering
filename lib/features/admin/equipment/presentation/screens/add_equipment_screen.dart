import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class AddEquipmentScreen extends StatefulWidget {
  const AddEquipmentScreen({super.key});

  @override
  State<AddEquipmentScreen> createState() => _AddEquipmentScreenState();
}

class _AddEquipmentScreenState extends State<AddEquipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _serialController = TextEditingController();
  final _manufacturerController = TextEditingController();

  final List<String> _categories = [
    'Compressors',
    'Boilers',
    'Slurry Pumps',
    'Hydraulic Presses',
    'Steam Turbines',
    'Power Transformers',
    'Piping & Valves',
  ];

  final List<String> _sites = [
    'Jamshedpur Plant B',
    'Haridwar Turbine Shop',
    'Angul Blast Furnace Unit',
    'Hazira Manufacturing Complex',
  ];

  late String _selectedCategory;
  late String _selectedSite;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _categories.first;
    _selectedSite = _sites.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _serialController.dispose();
    _manufacturerController.dispose();
    super.dispose();
  }

  void _saveEquipment() {
    if (_formKey.currentState?.validate() ?? false) {
      final newEquipment = EquipmentEntity(
        id: 'EQ-${DateTime.now().millisecondsSinceEpoch % 1000}',
        name: _nameController.text.trim(),
        equipmentCode: _codeController.text.trim(),
        serialNumber: _serialController.text.trim(),
        customerId: 'CUST-001',
        customerName: 'Tata Steel Systems',
        siteId: 'SITE-001',
        siteName: _selectedSite,
        category: _selectedCategory,
        manufacturer: _manufacturerController.text.trim(),
        installationDate: '23 Nov 2026',
        status: 'Operational',
        condition: 'Good',
        nextInspectionDate: '23 Dec 2026',
      );

      context.read<AdminBloc>().add(CreateEquipmentEvent(newEquipment));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Equipment registered into system!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add New Equipment'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Equipment Name / Model',
                hint: 'Enter equipment name / model',
                controller: _nameController,
                validator: (val) => InputValidators.validateRequired(val, 'Equipment name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Equipment Asset Code',
                hint: 'Enter equipment asset code',
                controller: _codeController,
                validator: (val) => InputValidators.validateRequired(val, 'Asset code'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Manufacturer Serial Number',
                hint: 'Enter manufacturer serial number',
                controller: _serialController,
                validator: (val) => InputValidators.validateRequired(val, 'Serial number'),
              ),
              const SizedBox(height: 16),
              CustomDropdownField<String>(
                label: 'Category',
                isRequired: true,
                value: _selectedCategory,
                prefixIcon: Icons.category_outlined,
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Manufacturer / OEM Brand',
                hint: 'Enter manufacturer / OEM brand',
                controller: _manufacturerController,
                validator: (val) => InputValidators.validateRequired(val, 'Manufacturer'),
              ),
              const SizedBox(height: 16),
              CustomDropdownField<String>(
                label: 'Plant / Site Assigned',
                isRequired: true,
                value: _selectedSite,
                prefixIcon: Icons.factory_outlined,
                items: _sites.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSite = val);
                },
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Save Equipment Asset',
                icon: Icons.save_outlined,
                onPressed: _saveEquipment,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
