import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/features/inspection_officer/dashboard/presentation/screens/officer_dashboard_screen.dart';
import 'package:astha_engineering/features/inspection_officer/assigned_inspections/presentation/screens/my_assigned_inspections_screen.dart';
import 'package:astha_engineering/features/inspection_officer/history/presentation/screens/officer_inspection_history_screen.dart';
import 'package:astha_engineering/features/common/profile/presentation/screens/profile_screen.dart';
import 'package:astha_engineering/features/common/qr_scanner/presentation/screens/qr_scanner_screen.dart';

class OfficerMainScreen extends StatefulWidget {
  const OfficerMainScreen({super.key});

  @override
  State<OfficerMainScreen> createState() => _OfficerMainScreenState();
}

class _OfficerMainScreenState extends State<OfficerMainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      OfficerDashboardScreen(
        onProfileTap: () => setState(() => _currentIndex = 3),
      ),
      const MyAssignedInspectionsScreen(isEmbedded: true),
      const OfficerInspectionHistoryScreen(isEmbedded: true),
      const ProfileScreen(isEmbedded: true),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outlineVariant, width: 1)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: AppSizes.bottomNavHeight,
            child: Row(
              children: [
                _buildNavItem(0, Icons.home, 'Home'),
                _buildNavItem(1, Icons.assignment_outlined, 'My Visits'),
                _buildCenterQrButton(),
                _buildNavItem(2, Icons.history, 'History'),
                _buildNavItem(3, Icons.person_outline, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterQrButton() {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const QrScannerScreen()),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.qr_code_scanner,
                size: 20,
                color: AppColors.onPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Scan QR',
              style: TextStyles.labelSm.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: isSelected ? AppColors.primary : AppColors.outline),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyles.labelSm.copyWith(
                color: isSelected ? AppColors.primary : AppColors.outline,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
