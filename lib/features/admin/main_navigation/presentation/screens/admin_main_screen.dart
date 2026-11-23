import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:astha_engineering/features/admin/customers/presentation/screens/customer_list_screen.dart';
import 'package:astha_engineering/features/admin/sites/presentation/screens/site_list_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    AdminDashboardScreen(),
    CustomerListScreen(isEmbedded: true),
    SiteListScreen(isEmbedded: true),
  ];

  @override
  void initState() {
    super.initState();
    context.read<AdminBloc>().add(LoadAdminDashboardEvent());
  }

  void _showMoreModulesSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLg)),
            border: Border(
              top: BorderSide(color: AppColors.outlineVariant, width: 1),
            ),
          ),
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'More Modules',
                      style: TextStyles.headlineSm.copyWith(color: AppColors.onSurface),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: AppColors.outline),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    _buildModuleTile(
                      icon: Icons.precision_manufacturing,
                      label: 'Equipment',
                      route: AppRoutes.adminEquipment,
                    ),
                    _buildModuleTile(
                      icon: Icons.badge_outlined,
                      label: 'Officers',
                      route: AppRoutes.adminOfficers,
                    ),
                    _buildModuleTile(
                      icon: Icons.fact_check_outlined,
                      label: 'Inspections',
                      route: AppRoutes.adminInspections,
                    ),
                    _buildModuleTile(
                      icon: Icons.description_outlined,
                      label: 'Reports',
                      route: AppRoutes.adminReports,
                    ),
                    _buildModuleTile(
                      icon: Icons.notifications_outlined,
                      label: 'Alerts',
                      route: AppRoutes.adminNotifications,
                    ),
                    _buildModuleTile(
                      icon: Icons.account_circle_outlined,
                      label: 'Profile',
                      route: AppRoutes.adminProfile,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.adminSettings);
                  },
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.settings_outlined, size: 20, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Settings & Security',
                          style: TextStyles.labelMd.copyWith(color: AppColors.onSurface),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModuleTile({
    required IconData icon,
    required String label,
    required String route,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: AppColors.primary),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyles.labelSm.copyWith(color: AppColors.onSurface),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.outlineVariant, width: 1),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: AppSizes.bottomNavHeight,
            child: Row(
              children: [
                _buildNavItem(0, Icons.home, 'Home'),
                _buildNavItem(1, Icons.apartment, 'Customers'),
                _buildNavItem(2, Icons.location_city, 'Sites'),
                Expanded(
                  child: InkWell(
                    onTap: _showMoreModulesSheet,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.grid_view, size: 22, color: AppColors.outline),
                        const SizedBox(height: 3),
                        Text(
                          'More',
                          style: TextStyles.labelSm.copyWith(color: AppColors.outline),
                        ),
                      ],
                    ),
                  ),
                ),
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
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primary : AppColors.outline,
            ),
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
