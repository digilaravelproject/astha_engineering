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
import 'package:astha_engineering/features/common/equipment_templates/data/datasources/equipment_template_local_datasource.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';

class AssignInspectionScreen extends StatefulWidget {
  const AssignInspectionScreen({super.key});

  @override
  State<AssignInspectionScreen> createState() => _AssignInspectionScreenState();
}

class _AssignInspectionScreenState extends State<AssignInspectionScreen> {
  final EquipmentTemplateLocalDataSource _templateDataSource = EquipmentTemplateLocalDataSourceImpl();
  List<EquipmentTemplateEntity> _templates = [];
  bool _isLoadingTemplates = true;

  final List<String> _customers = [
    'Tata Steel Systems',
    'Bharat Heavy Electricals Ltd (BHEL)',
    'Jindal Steel & Power',
    'Larsen & Toubro Heavy Eng',
  ];

  final Map<String, List<String>> _customerSites = {
    'Tata Steel Systems': ['Jamshedpur Plant B', 'Kalinganagar Complex'],
    'Bharat Heavy Electricals Ltd (BHEL)': ['Haridwar Turbine Shop', 'Bhopal Heavy Electricals Unit'],
    'Jindal Steel & Power': ['Angul Blast Furnace Unit', 'Raigarh Steel Plant'],
    'Larsen & Toubro Heavy Eng': ['Hazira Manufacturing Complex', 'Coimbatore Precision Unit'],
  };

  final Map<String, List<String>> _typeEquipments = {
    'TOWER_CRANE_LUFFING_CRANE': [
      'Potain MC 205 B (AE-TC-1041)',
      'Liebherr 280 EC-H (AE-TC-1042)',
      'Zoomlion TC7035 (AE-TC-1043)',
      'ACE 5510 Tower Crane (AE-TC-1044)',
    ],
    'PASSENGER_MATERIAL_HOIST': [
      'Alimak SC 200/200 Dual Cage (AE-MH-2081)',
      'Spartan Passenger Hoist 2T (AE-MH-2082)',
      'ElectroMech Material Lift (AE-MH-2083)',
      'Jaypee Heavy Builder Hoist (AE-MH-2084)',
    ],
    'ROPE_SUSPENDED_PLATFORM_CRADLES': [
      'ZLP630 Suspended Platform (AE-SRP-3011)',
      'Shenxi Facade Cradle 6M (AE-SRP-3012)',
      'Power Climber SRP Unit (AE-SRP-3013)',
      'Ketong ZLP800 Heavy Cradle (AE-SRP-3014)',
    ],
  };

  final List<String> _officers = [
    'Rajesh Nair (AE-OFF-018)',
    'Sunil Sharma (AE-OFF-019)',
    'Amit Kumar (AE-OFF-020)',
    'Pooja Verma (AE-OFF-021)',
  ];

  String _selectedEquipmentTypeId = 'TOWER_CRANE_LUFFING_CRANE';
  late String _selectedCustomer;
  late String _selectedSite;
  late String _selectedEquipment;
  late String _selectedOfficer;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 2));
  final _notesController = TextEditingController(text: 'Statutory compliance safety audit as per Factories Act & IS standards.');

  @override
  void initState() {
    super.initState();
    _selectedCustomer = _customers.first;
    _selectedSite = _customerSites[_selectedCustomer]!.first;
    _selectedEquipment = _typeEquipments[_selectedEquipmentTypeId]!.first;
    _selectedOfficer = _officers.first;
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    try {
      final templates = await _templateDataSource.loadTemplates();
      if (mounted) {
        setState(() {
          _templates = templates;
          _isLoadingTemplates = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingTemplates = false);
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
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
      setState(() {
        _selectedDate = picked;
      });
    }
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
              'Assign inspection for $_selectedEquipment at $_selectedSite to Officer $_selectedOfficer for ${DateTimeUtils.formatDate(_selectedDate)}?',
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
                'Officer will receive dynamic audit checklist for this equipment type on their mobile app.',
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
                equipmentId: 'EQ-${DateTime.now().millisecondsSinceEpoch % 10000}',
                equipmentName: _selectedEquipment.split(' (').first,
                equipmentTypeId: _selectedEquipmentTypeId,
                siteId: 'SITE-001',
                siteName: _selectedSite,
                customerId: 'CUST-001',
                customerName: _selectedCustomer,
                officerId: 'OFF-018',
                officerName: _selectedOfficer.split(' (').first,
                scheduledDate: DateTimeUtils.formatDate(_selectedDate),
                status: 'Pending',
                condition: 'Good',
                remarks: _notesController.text,
                summary: 'Dispatched for dynamic site safety audit.',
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
    final availableSites = _customerSites[_selectedCustomer] ?? [_customerSites.values.first.first];
    final availableEquipments = _typeEquipments[_selectedEquipmentTypeId] ?? _typeEquipments.values.first;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Assign Inspection Visit'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          children: [
            // 1. Dynamic Equipment Type Selector
            if (!_isLoadingTemplates && _templates.isNotEmpty) ...[
              CustomDropdownField<String>(
                label: 'Equipment Audit Type (Template)',
                value: _selectedEquipmentTypeId,
                prefixIcon: Icons.category_outlined,
                items: _templates
                    .map((t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(t.name, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedEquipmentTypeId = val;
                      final eqs = _typeEquipments[val] ?? [];
                      if (eqs.isNotEmpty) {
                        _selectedEquipment = eqs.first;
                      }
                    });
                  }
                },
                helperText: 'Selects the dynamic audit checklist form for the officer',
              ),
              const SizedBox(height: 16),
            ],

            // 2. Customer
            CustomDropdownField<String>(
              label: 'Customer Entity',
              value: _selectedCustomer,
              prefixIcon: Icons.business_outlined,
              items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedCustomer = val;
                    _selectedSite = _customerSites[val]!.first;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // 3. Plant / Site
            CustomDropdownField<String>(
              label: 'Plant / Site',
              value: _selectedSite,
              prefixIcon: Icons.factory_outlined,
              items: availableSites.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedSite = val);
                }
              },
            ),
            const SizedBox(height: 16),

            // 4. Machinery Asset
            CustomDropdownField<String>(
              label: 'Equipment Asset',
              value: _selectedEquipment,
              prefixIcon: Icons.precision_manufacturing_outlined,
              items: availableEquipments.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedEquipment = val);
                }
              },
            ),
            const SizedBox(height: 16),

            // 5. Inspection Officer
            CustomDropdownField<String>(
              label: 'Select Inspection Officer',
              value: _selectedOfficer,
              prefixIcon: Icons.badge_outlined,
              items: _officers.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedOfficer = val);
                }
              },
            ),
            const SizedBox(height: 16),

            // 6. Scheduled Date
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scheduled Audit Date',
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
                        const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.outline),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            DateTimeUtils.formatDate(_selectedDate),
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

            // 7. Special Notes
            CustomTextField(
              label: 'Special Instructions / Notes',
              controller: _notesController,
              maxLines: 3,
            ),
            const SizedBox(height: 28),

            // 8. Assign Button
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
