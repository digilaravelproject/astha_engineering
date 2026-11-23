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

class RescheduleInspectionScreen extends StatefulWidget {
  final InspectionEntity? inspection;

  const RescheduleInspectionScreen({super.key, this.inspection});

  @override
  State<RescheduleInspectionScreen> createState() => _RescheduleInspectionScreenState();
}

class _RescheduleInspectionScreenState extends State<RescheduleInspectionScreen> {
  final _dateController = TextEditingController(text: '02 Dec 2026');
  final _reasonController = TextEditingController(text: 'Plant maintenance shutdown scheduled by customer.');

  @override
  void dispose() {
    _dateController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _reschedule() {
    final inspId = widget.inspection?.id ?? 'INSP-892';
    context.read<AdminBloc>().add(
          RescheduleInspectionEvent(
            inspectionId: inspId,
            newDate: _dateController.text.trim(),
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Inspection visit rescheduled and officer notified!'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Reschedule Inspection'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select New Schedule Date',
              style: TextStyles.headlineSm.copyWith(color: AppColors.onSurface),
            ),
            const SizedBox(height: 6),
            Text(
              'Updating will adjust officer route queue and alert plant customer.',
              style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'New Inspection Date',
              controller: _dateController,
              prefixIcon: Icons.calendar_month,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Reason for Rescheduling',
              controller: _reasonController,
              maxLines: 3,
            ),
            const SizedBox(height: 28),
            CustomButton(
              text: 'Confirm Reschedule',
              icon: Icons.update,
              onPressed: _reschedule,
            ),
          ],
        ),
      ),
    );
  }
}
