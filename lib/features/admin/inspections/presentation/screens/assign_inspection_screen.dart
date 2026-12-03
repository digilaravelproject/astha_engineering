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
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/customers/presentation/bloc/customer_bloc.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/equipment/presentation/bloc/equipment_bloc.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import 'package:astha_engineering/features/admin/officers/domain/entities/officer_entity.dart';
import 'package:astha_engineering/features/admin/officers/presentation/bloc/officer_bloc.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/usecases/get_equipment_templates_usecase.dart';

class AssignInspectionScreen extends StatefulWidget {
  const AssignInspectionScreen({super.key});

  @override
  State<AssignInspectionScreen> createState() => _AssignInspectionScreenState();
}

class _AssignInspectionScreenState extends State<AssignInspectionScreen> {
  // ── Equipment Templates (API with local fallback) ─────────────────
  final GetEquipmentTemplatesUseCase _getTemplatesUseCase =
      sl<GetEquipmentTemplatesUseCase>();
  List<EquipmentTemplateEntity> _templates = [];
  bool _isLoadingTemplates = true;
  String _selectedEquipmentTypeId = '';

  // ── Selected values (entities with real IDs) ─────────────────────
  CustomerEntity? _selectedCustomer;
  SiteEntity? _selectedSite;
  EquipmentEntity? _selectedEquipment;
  OfficerEntity? _selectedOfficer;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 2));
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTemplates();
    // Load customers and officers via existing global Blocs
    context.read<CustomerBloc>().add(const LoadCustomersEvent(refresh: true));
    context.read<OfficerBloc>().add(const LoadOfficersEvent(refresh: true));
    context.read<EquipmentBloc>().add(const LoadEquipmentEvent(refresh: true));
  }

  Future<void> _loadTemplates() async {
    try {
      final templates = await _getTemplatesUseCase();
      if (mounted) {
        setState(() {
          _templates = templates;
          _isLoadingTemplates = false;
          if (templates.isNotEmpty) {
            _selectedEquipmentTypeId = templates.first.id;
          }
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

  /// Customer change → reset site → fetch sites for new customer
  void _onCustomerChanged(CustomerEntity customer) {
    setState(() {
      _selectedCustomer = customer;
      _selectedSite = null; // reset site when customer changes
    });
    // Fetch sites for selected customer via /admin/sites (adminCustomerSites)
    context
        .read<CustomerBloc>()
        .add(LoadCustomerSitesEvent(customer.id, refresh: true));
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
    final customer = _selectedCustomer;
    final site = _selectedSite;
    final officer = _selectedOfficer;

    final equipment = _selectedEquipment;

    if (customer == null ||
        site == null ||
        equipment == null ||
        officer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusDefault)),
        title: Text('Confirm Assignment', style: TextStyles.headlineSm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Assign inspection at ${site.name} (${customer.name}) to Officer ${officer.name} for ${DateTimeUtils.formatDate(_selectedDate)}?',
              style: TextStyles.bodyMd
                  .copyWith(color: AppColors.onSurfaceVariant),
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
                style: TextStyles.bodySm
                    .copyWith(color: AppColors.onSecondaryContainer),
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
            onPressed: () async {
              final ts = DateTime.now().millisecondsSinceEpoch % 1000;
              final scheduledAt =
                  '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')} 10:00:00';
              final newInsp = InspectionEntity(
                id: 'INSP-$ts',
                inspectionCode: 'AE-INSP-$ts',
                equipmentId: equipment.id,
                equipmentName: equipment.name,
                equipmentTypeId: _selectedEquipmentTypeId,
                siteId: site.id,
                siteName: site.name,
                customerId: customer.id,
                customerName: customer.name,
                officerId: officer.id,
                officerName: officer.name,
                scheduledDate: scheduledAt,
                status: 'Pending',
                condition: 'Good',
                remarks: _notesController.text.trim(),
                summary: 'Dispatched for dynamic site safety audit.',
              );

              Navigator.pop(dialogCtx);
              final adminBloc = context.read<AdminBloc>();
              final result = await adminBloc.inspectionRepository.assignInspection(newInsp);
              if (!mounted) return;
              if (result.success) {
                adminBloc.add(LoadAdminDashboardEvent());
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Inspection assigned successfully'),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result.failure?.message ?? 'Failed to assign inspection',
                    ),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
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
      body: BlocBuilder<CustomerBloc, CustomerState>(
        builder: (context, customerState) {
          return BlocBuilder<OfficerBloc, OfficerState>(
            builder: (context, officerState) {
              final customers = customerState.customers;
              final customerSites = customerState.customerSites;
              final officers = officerState.officers;

              final isLoadingCustomers =
                  customerState.status == CustomerViewStatus.loading &&
                      customers.isEmpty;
              final isLoadingSites = customerState.isCustomerSitesLoading;
              final isLoadingOfficers =
                  officerState.status == OfficerViewStatus.loading &&
                      officers.isEmpty;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.pageMargin),
                child: Column(
                  children: [
                    // ── 1. Equipment Audit Type (Template) ─────────────
                    if (!_isLoadingTemplates && _templates.isNotEmpty) ...[
                      CustomDropdownField<String>(
                        label: 'Equipment Audit Type (Template)',
                        isRequired: true,
                        value: _selectedEquipmentTypeId.isNotEmpty
                            ? _selectedEquipmentTypeId
                            : null,
                        prefixIcon: Icons.category_outlined,
                        items: _templates
                            .map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Text(t.name,
                                    overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedEquipmentTypeId = val);
                          }
                        },
                        helperText:
                            'Selects the dynamic audit checklist form for the officer',
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── 2. Customer Entity ──────────────────────────────
                    if (isLoadingCustomers)
                      _buildLoadingDropdown('Customer Entity')
                    else if (customers.isEmpty)
                      _buildEmptyDropdown(
                        'Customer Entity',
                        'No customers found',
                        onRetry: () => context
                            .read<CustomerBloc>()
                            .add(const LoadCustomersEvent(refresh: true)),
                      )
                    else
                      CustomDropdownField<String>(
                        label: 'Customer Entity',
                        isRequired: true,
                        hint: 'Select customer',
                        value: _selectedCustomer?.id,
                        prefixIcon: Icons.business_outlined,
                        items: customers
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c.id,
                                child: Text(c.name,
                                    overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          final customer =
                              customers.firstWhere((c) => c.id == val);
                          _onCustomerChanged(customer);
                        },
                      ),
                    const SizedBox(height: 16),

                    // ── 3. Plant / Site ─────────────────────────────────
                    if (_selectedCustomer == null)
                      _buildDisabledDropdown('Plant / Site',
                          hint: 'Select a customer first')
                    else if (isLoadingSites)
                      _buildLoadingDropdown('Plant / Site')
                    else if (customerSites.isEmpty)
                      _buildEmptyDropdown(
                        'Plant / Site',
                        'No sites for this customer',
                        onRetry: () => context.read<CustomerBloc>().add(
                              LoadCustomerSitesEvent(
                                _selectedCustomer!.id,
                                refresh: true,
                              ),
                            ),
                      )
                    else
                      CustomDropdownField<String>(
                        label: 'Plant / Site',
                        isRequired: true,
                        hint: 'Select site',
                        value: _selectedSite?.id,
                        prefixIcon: Icons.factory_outlined,
                        items: customerSites
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s.id,
                                child: Text(s.name,
                                    overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          final site =
                              customerSites.firstWhere((s) => s.id == val);
                          setState(() {
                            _selectedSite = site;
                            _selectedEquipment = null;
                          });
                        },
                      ),
                    const SizedBox(height: 16),

                    // ── 3b. Select Equipment ────────────────────────────
                    if (_selectedSite == null)
                      _buildDisabledDropdown(
                        'Select Equipment',
                        hint: 'Select a site first',
                      )
                    else
                      BlocBuilder<EquipmentBloc, EquipmentState>(
                      builder: (context, eqState) {
                        final allEq = eqState.equipment;
                        final siteEq = _selectedSite != null
                            ? allEq
                                .where((e) => e.siteId == _selectedSite!.id)
                                .toList()
                            : allEq;
                        final eqList = siteEq.isNotEmpty ? siteEq : allEq;
                        final isLoadingEq =
                            eqState.status == EquipmentViewStatus.loading &&
                                allEq.isEmpty;

                        if (isLoadingEq) {
                          return _buildLoadingDropdown('Select Equipment');
                        }
                        if (eqList.isEmpty) {
                          return _buildEmptyDropdown(
                            'Select Equipment',
                            'No equipment found',
                            onRetry: () => context
                                .read<EquipmentBloc>()
                                .add(const LoadEquipmentEvent(refresh: true)),
                          );
                        }

                        final currentId = _selectedEquipment != null &&
                                eqList.any((e) => e.id == _selectedEquipment!.id)
                            ? _selectedEquipment!.id
                            : null;

                        return CustomDropdownField<String>(
                          label: 'Select Equipment',
                          isRequired: true,
                          hint: 'Select equipment',
                          value: currentId,
                          prefixIcon: Icons.precision_manufacturing_outlined,
                          items: eqList
                              .map(
                                (e) => DropdownMenuItem<String>(
                                  value: e.id,
                                  child: Text(
                                    '${e.name} (${e.serialNumber})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            final eq = eqList.firstWhere((e) => e.id == val);
                            setState(() => _selectedEquipment = eq);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // ── 4. Select Inspection Officer ────────────────────
                    if (isLoadingOfficers)
                      _buildLoadingDropdown('Select Inspection Officer')
                    else if (officers.isEmpty)
                      _buildEmptyDropdown(
                        'Select Inspection Officer',
                        'No inspection officers found',
                        onRetry: () => context
                            .read<OfficerBloc>()
                            .add(const LoadOfficersEvent(refresh: true)),
                      )
                    else
                      CustomDropdownField<String>(
                        label: 'Select Inspection Officer',
                        isRequired: true,
                        hint: 'Select inspection officer',
                        value: _selectedOfficer?.id,
                        prefixIcon: Icons.badge_outlined,
                        items: officers
                            .map(
                              (o) => DropdownMenuItem<String>(
                                value: o.id,
                                child: Text(
                                  '${o.name} (${o.officerCode})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          final officer =
                              officers.firstWhere((o) => o.id == val);
                          setState(() => _selectedOfficer = officer);
                        },
                      ),
                    const SizedBox(height: 16),

                    // ── 5. Scheduled Audit Date ─────────────────────────
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            text: 'Scheduled Audit Date',
                            style: TextStyles.labelMd
                                .copyWith(color: AppColors.onSurface),
                            children: const [
                              TextSpan(
                                text: ' *',
                                style: TextStyle(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusSm),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusSm),
                              border:
                                  Border.all(color: AppColors.outlineVariant),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined,
                                    size: 20, color: AppColors.outline),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    DateTimeUtils.formatDate(_selectedDate),
                                    style: TextStyles.bodyMd
                                        .copyWith(color: AppColors.onSurface),
                                  ),
                                ),
                                const Icon(Icons.edit_calendar_outlined,
                                    size: 20, color: AppColors.primary),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── 6. Special Notes ────────────────────────────────
                    CustomTextField(
                      label: 'Special Instructions / Notes',
                      controller: _notesController,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 28),

                    // ── 7. Assign Button ────────────────────────────────
                    CustomButton(
                      text: 'Assign Inspection',
                      icon: Icons.add_task,
                      onPressed: _showConfirmModal,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ── Helper widgets ─────────────────────────────────────────────────

  Widget _buildLoadingDropdown(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyles.labelMd.copyWith(color: AppColors.onSurface)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Text('Loading $label...',
                  style: TextStyles.bodyMd
                      .copyWith(color: AppColors.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyDropdown(
    String label,
    String message, {
    required VoidCallback onRetry,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyles.labelMd.copyWith(color: AppColors.onSurface)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.errorContainer,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 18, color: AppColors.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(message,
                    style: TextStyles.bodySm
                        .copyWith(color: AppColors.onErrorContainer)),
              ),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(50, 30)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDisabledDropdown(String label, {String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyles.labelMd.copyWith(color: AppColors.onSurface)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Text(
            hint ?? 'Not available',
            style:
                TextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
