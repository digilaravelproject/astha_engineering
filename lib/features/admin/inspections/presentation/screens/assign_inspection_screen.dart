import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

class AssignInspectionScreen extends StatefulWidget {
  const AssignInspectionScreen({super.key});

  @override
  State<AssignInspectionScreen> createState() => _AssignInspectionScreenState();
}

class _AssignInspectionScreenState extends State<AssignInspectionScreen> {
  final _customerController = TextEditingController(text: 'Tata Steel Systems');
  final _siteController = TextEditingController(text: 'Jamshedpur Plant B');
  final _equipmentController = TextEditingController(text: 'Rotary Screw Compressor (AE-EQ-1042)');
  final _officerController = TextEditingController(text: 'Rajesh Nair (AE-OFF-018)');
  final _dateController = TextEditingController(text: '28 Nov 2026');
  final _notesController = TextEditingController(text: 'Quarterly compliance audit and pressure gauge verification.');

  @override
  void dispose() {
    _customerController.dispose();
    _siteController.dispose();
    _equipmentController.dispose();
    _officerController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showConfirmModal() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusDefault)),
        title: Text('Confirm Assignment', style: TextStyles.headlineSm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Assign inspection for Rotary Screw Compressor at Jamshedpur Plant B to Officer Rajesh Nair for 28 Nov 2026?',
              style: TextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Text(
                'Officer will receive an instant push notification on their mobile device.',
                style: TextStyles.bodySm.copyWith(color: AppColors.onSecondaryContainer),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newInsp = InspectionEntity(
                id: 'INSP-${DateTime.now().millisecondsSinceEpoch % 1000}',
                inspectionCode: 'AE-INSP-${DateTime.now().millisecondsSinceEpoch % 1000}',
                equipmentId: 'EQ-1042',
                equipmentName: 'Rotary Screw Compressor',
                siteId: 'SITE-001',
                siteName: 'Jamshedpur Plant B',
                customerId: 'CUST-001',
                customerName: 'Tata Steel Systems',
                officerId: 'OFF-018',
                officerName: 'Rajesh Nair',
                scheduledDate: _dateController.text,
                status: 'Pending',
                condition: 'Good',
                remarks: _notesController.text,
                summary: 'Dispatched for site safety inspection.',
              );

              context.read<AdminBloc>().add(AssignNewInspectionEvent(newInsp));
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Inspection visit assigned successfully!'),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Confirm Assign'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Assign Inspection Visit'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            CustomTextField(
              label: 'Customer Entity',
              controller: _customerController,
              suffix: const Icon(Icons.arrow_drop_down, color: AppColors.outline),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Plant / Site',
              controller: _siteController,
              suffix: const Icon(Icons.arrow_drop_down, color: AppColors.outline),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Equipment Asset',
              controller: _equipmentController,
              suffix: const Icon(Icons.arrow_drop_down, color: AppColors.outline),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Select Inspection Officer',
              controller: _officerController,
              prefixIcon: Icons.badge_outlined,
              suffix: const Icon(Icons.arrow_drop_down, color: AppColors.outline),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Scheduled Audit Date',
              controller: _dateController,
              prefixIcon: Icons.calendar_today_outlined,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Special Instructions / Notes',
              controller: _notesController,
              maxLines: 3,
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Assign Inspection',
              icon: Icons.add_task,
              onPressed: _showConfirmModal,
            ),
          ],
        ),
      ),
    );
  }
}
