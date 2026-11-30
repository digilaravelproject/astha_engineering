import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/features/customer/dashboard/presentation/screens/customer_dashboard_screen.dart';
import 'package:astha_engineering/features/customer/sites/presentation/screens/customer_my_sites_screen.dart';
import 'package:astha_engineering/features/customer/equipment/presentation/screens/customer_equipment_list_screen.dart';
import 'package:astha_engineering/features/customer/reports/presentation/screens/customer_report_list_screen.dart';
import 'package:astha_engineering/features/common/profile/presentation/screens/profile_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      CustomerDashboardScreen(
        onProfileTap: () => setState(() => _currentIndex = 4),
      ),
      const CustomerMySitesScreen(isEmbedded: true),
      const CustomerEquipmentListScreen(isEmbedded: true),
      const CustomerReportListScreen(isEmbedded: true),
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
                _buildNavItem(1, Icons.factory_outlined, 'Sites'),
                _buildNavItem(2, Icons.precision_manufacturing, 'Equipment'),
                _buildNavItem(3, Icons.description_outlined, 'Reports'),
                _buildNavItem(4, Icons.person_outline, 'Profile'),
              ],
            ),
          ),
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
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
