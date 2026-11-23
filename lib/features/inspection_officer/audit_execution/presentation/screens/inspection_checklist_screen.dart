import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class InspectionChecklistScreen extends StatefulWidget {
  const InspectionChecklistScreen({super.key});

  @override
  State<InspectionChecklistScreen> createState() => _InspectionChecklistScreenState();
}

class _InspectionChecklistScreenState extends State<InspectionChecklistScreen> {
  final List<Map<String, dynamic>> _checklist = [
    {'title': 'Physical casing & safety guards intact', 'status': 'Pass'},
    {'title': 'Oil level & lubrication check', 'status': 'Pass'},
    {'title': 'Air intake filter assembly status', 'status': 'Needs Attention'},
    {'title': 'Vibration levels within ISO threshold', 'status': 'Pass'},
    {'title': 'Safety relief valve blow-off test', 'status': 'Pass'},
    {'title': 'Electrical earthing & motor terminal box', 'status': 'Pass'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Inspection Checklist', subtitle: 'Step 1 of 6 • INSP-892'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Standard Safety & Mechanical Checklist', style: TextStyles.titleLg),
            const SizedBox(height: 6),
            Text('Mark condition for each ISO 9001 audit item.', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _checklist.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = _checklist[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['title'] as String, style: TextStyles.titleMd),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _buildOption(index, 'Pass', Icons.check_circle, AppColors.success),
                          const SizedBox(width: 8),
                          _buildOption(index, 'Needs Attention', Icons.warning_amber, AppColors.warning),
                          const SizedBox(width: 8),
                          _buildOption(index, 'Fail', Icons.cancel, AppColors.error),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Next: Equipment Parameters',
              icon: Icons.arrow_forward,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.officerParameterInspection),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(int index, String label, IconData icon, Color activeColor) {
    final isSelected = _checklist[index]['status'] == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _checklist[index]['status'] = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.15) : AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(
              color: isSelected ? activeColor : AppColors.outlineVariant,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: isSelected ? activeColor : AppColors.outline),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyles.labelSm.copyWith(
                    color: isSelected ? activeColor : AppColors.onSurfaceVariant,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
