import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/date_time_utils.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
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
  DateTime _newDate = DateTime.now().add(const Duration(days: 6));

  final List<String> _reasons = [
    'Plant maintenance shutdown scheduled by customer',
    'Equipment awaiting spare parts delivery',
    'Emergency inspector reassignment',
    'Client requested date postponement',
    'Adverse weather / site safety lock',
    'Other specific operational reason',
  ];

  late String _selectedReason;
  final _customNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedReason = _reasons.first;
  }

  @override
  void dispose() {
    _customNotesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _newDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.onPrimary,
              onSurface: AppColors.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _newDate = picked);
    }
  }

  void _reschedule() {
    final inspId = widget.inspection?.id ?? 'INSP-892';
    context.read<AdminBloc>().add(
          RescheduleInspectionEvent(
            inspectionId: inspId,
            newDate: DateTimeUtils.formatDate(_newDate),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Inspection Date',
                  style: TextStyles.labelMd.copyWith(color: AppColors.onSurface),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 20, color: AppColors.outline),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            DateTimeUtils.formatDate(_newDate),
                            style: TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
                          ),
                        ),
                        const Icon(Icons.edit_calendar_outlined, size: 20, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomDropdownField<String>(
              label: 'Reason for Rescheduling',
              value: _selectedReason,
              prefixIcon: Icons.help_outline,
              items: _reasons.map((r) => DropdownMenuItem(value: r, child: Text(r, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedReason = val);
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Additional Remarks (Optional)',
              controller: _customNotesController,
              hint: 'Optional operational context...',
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
