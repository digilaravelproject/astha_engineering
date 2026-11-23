import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';

class EditEquipmentScreen extends StatefulWidget {
  final EquipmentEntity? equipment;

  const EditEquipmentScreen({super.key, this.equipment});

  @override
  State<EditEquipmentScreen> createState() => _EditEquipmentScreenState();
}

class _EditEquipmentScreenState extends State<EditEquipmentScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _serialController;
  late final TextEditingController _manufacturerController;

  @override
  void initState() {
    super.initState();
    final eq = widget.equipment;
    _nameController = TextEditingController(text: eq?.name ?? 'Rotary Screw Compressor');
    _codeController = TextEditingController(text: eq?.equipmentCode ?? 'AE-EQ-1042');
    _serialController = TextEditingController(text: eq?.serialNumber ?? 'RSC-2024-8841');
    _manufacturerController = TextEditingController(text: eq?.manufacturer ?? 'Atlas Copco India Ltd.');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _serialController.dispose();
    _manufacturerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Edit Equipment'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            CustomTextField(
              label: 'Equipment Name',
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Asset Code',
              controller: _codeController,
              enabled: false,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Serial Number',
              controller: _serialController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Manufacturer',
              controller: _manufacturerController,
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Save Equipment Changes',
              icon: Icons.check,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Equipment details updated successfully!'),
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
