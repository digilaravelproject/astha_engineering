import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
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
  final _codeController = TextEditingController(text: 'AE-EQ-${DateTime.now().millisecondsSinceEpoch % 10000}');
  final _serialController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Compressors');
  final _manufacturerController = TextEditingController();
  final _siteController = TextEditingController(text: 'Jamshedpur Plant B');

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _serialController.dispose();
    _categoryController.dispose();
    _manufacturerController.dispose();
    _siteController.dispose();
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
        siteName: _siteController.text.trim(),
        category: _categoryController.text.trim(),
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
                hint: 'e.g., Rotary Screw Compressor 110kW',
                controller: _nameController,
                validator: (val) => InputValidators.validateRequired(val, 'Equipment name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Equipment Asset Code',
                controller: _codeController,
                validator: (val) => InputValidators.validateRequired(val, 'Asset code'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Manufacturer Serial Number',
                hint: 'e.g., RSC-2024-9988',
                controller: _serialController,
                validator: (val) => InputValidators.validateRequired(val, 'Serial number'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Category',
                hint: 'e.g., Boilers, Compressors, Pumps, Presses',
                controller: _categoryController,
                validator: (val) => InputValidators.validateRequired(val, 'Category'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Manufacturer / OEM Brand',
                hint: 'e.g., Atlas Copco India Ltd.',
                controller: _manufacturerController,
                validator: (val) => InputValidators.validateRequired(val, 'Manufacturer'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Plant / Site Assigned',
                controller: _siteController,
                validator: (val) => InputValidators.validateRequired(val, 'Site'),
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
