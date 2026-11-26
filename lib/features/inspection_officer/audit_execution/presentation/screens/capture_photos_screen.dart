import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CapturePhotosScreen extends StatelessWidget {
  const CapturePhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Equipment Photos', subtitle: 'Step 2 of 5 • Visual Evidence'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attach Geo-Tagged Evidence Photos', style: TextStyles.titleLg),
            const SizedBox(height: 4),
            Text('Capture nameplate, gauges, and overall machine condition.', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildPhotoSlot('Asset Nameplate', isCaptured: true),
                _buildPhotoSlot('Pressure Dial', isCaptured: true),
                _buildPhotoSlot('Coupling Joint', isCaptured: false),
                _buildPhotoSlot('Control Panel', isCaptured: false),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Before/After View',
                    variant: ButtonVariant.secondary,
                    icon: Icons.compare,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.officerBeforeAfterPhotos),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Next: Field Observations',
                    icon: Icons.arrow_forward,
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.officerAddObservation),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSlot(String label, {bool isCaptured = false}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(
          color: isCaptured ? AppColors.success : AppColors.outlineVariant,
          width: isCaptured ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCaptured ? Icons.check_circle : Icons.camera_alt_outlined,
            size: 32,
            color: isCaptured ? AppColors.success : AppColors.outline,
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyles.labelSm),
          const SizedBox(height: 2),
          Text(
            isCaptured ? 'Captured (Geo-OK)' : 'Tap to capture',
            style: TextStyles.bodySm.copyWith(
              color: isCaptured ? AppColors.success : AppColors.outline,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
