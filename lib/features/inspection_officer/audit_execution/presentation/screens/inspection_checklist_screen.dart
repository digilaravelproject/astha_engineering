import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_loader.dart';
import 'package:astha_engineering/features/common/equipment_templates/data/datasources/equipment_template_local_datasource.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class InspectionChecklistScreen extends StatefulWidget {
  final String? initialTemplateId;

  const InspectionChecklistScreen({super.key, this.initialTemplateId});

  @override
  State<InspectionChecklistScreen> createState() => _InspectionChecklistScreenState();
}

class _InspectionChecklistScreenState extends State<InspectionChecklistScreen> {
  final EquipmentTemplateLocalDataSource _dataSource = EquipmentTemplateLocalDataSourceImpl();
  List<EquipmentTemplateEntity> _allTemplates = [];
  EquipmentTemplateEntity? _activeTemplate;
  bool _isLoading = true;

  // Stores responses for checkpoints: checkpointCode -> selectedOption (e.g. "3.1" -> "Ok")
  final Map<String, String> _checkpointResponses = {};

  // Stores responses for identification specifications: fieldCode -> text value
  final Map<String, String> _identificationValues = {};

  // Test values
  bool _visualTestPass = true;
  String _loadTestKg = '1250';
  String _dropTestMode = 'Load Test';

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    try {
      final templates = await _dataSource.loadTemplates();
      if (!mounted) return;

      setState(() {
        _allTemplates = templates;
        final targetId = widget.initialTemplateId ?? 'TOWER_CRANE_LUFFING_CRANE';
        _activeTemplate = templates.firstWhere(
          (t) => t.id == targetId,
          orElse: () => templates.first,
        );
        _initResponsesForTemplate(_activeTemplate!);
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _initResponsesForTemplate(EquipmentTemplateEntity template) {
    _checkpointResponses.clear();
    for (final cp in template.checkpoints) {
      _checkpointResponses[cp.code] = cp.options.first; // Default to Ok / Yes
    }
    _identificationValues.clear();
    for (final field in template.identificationFields) {
      if (field.options.isNotEmpty) {
        _identificationValues[field.code] = field.options.first;
      }
    }
  }

  void _switchTemplate(EquipmentTemplateEntity template) {
    setState(() {
      _activeTemplate = template;
      _initResponsesForTemplate(template);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Dynamic Inspection Checklist'),
        body: Center(child: CustomLoader()),
      );
    }

    if (_activeTemplate == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Inspection Checklist'),
        body: Center(child: Text('No audit templates available.')),
      );
    }

    final totalItems = _activeTemplate!.checkpoints.length;
    final completedItems = _checkpointResponses.length;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: _activeTemplate!.name,
        subtitle: '${_activeTemplate!.documentCode} • Step 1 of 2',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Template Switcher Tabs (Crane, Hoist, Cradle)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _allTemplates.map((template) {
                  final isSelected = _activeTemplate!.id == template.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        template.name,
                        style: TextStyles.labelSm.copyWith(
                          color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.outlineVariant,
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) _switchTemplate(template);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Document Banner & Completion Progress
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _activeTemplate!.subtitle,
                          style: TextStyles.titleMd.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: Text(
                          _activeTemplate!.documentCode,
                          style: TextStyles.monoSm.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.verified_outlined, size: 16, color: AppColors.primaryContainer),
                      const SizedBox(width: 6),
                      Text(
                        'Total $totalItems Checkpoints • $completedItems Evaluated',
                        style: TextStyles.bodySm.copyWith(color: AppColors.primaryContainer),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Technical Identification / Description Section (Collapsible Card)
            _buildIdentificationSection(),
            const SizedBox(height: 16),

            // 4. Section Header for Check Points
            Text(
              'Inspection Check Points',
              style: TextStyles.titleLg.copyWith(color: AppColors.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              'Official checklist criteria from Aastha Safe Link Engineering audit protocol.',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
            const SizedBox(height: 12),

            // 5. Dynamic Check Points List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _activeTemplate!.checkpoints.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final cp = _activeTemplate!.checkpoints[index];
                final currentVal = _checkpointResponses[cp.code] ?? cp.options.first;

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              cp.code,
                              style: TextStyles.monoSm.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cp.title,
                              style: TextStyles.titleMd.copyWith(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: cp.options.map((opt) {
                          final isSelected = currentVal == opt;
                          Color activeColor = AppColors.primary;
                          IconData activeIcon = Icons.check_circle;

                          if (opt == 'Ok' || opt == 'Yes') {
                            activeColor = AppColors.success;
                            activeIcon = Icons.check_circle_outline;
                          } else if (opt == 'Not Ok' || opt == 'No') {
                            activeColor = AppColors.error;
                            activeIcon = Icons.cancel_outlined;
                          } else if (opt == 'NA') {
                            activeColor = AppColors.outline;
                            activeIcon = Icons.remove_circle_outline;
                          }

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _checkpointResponses[cp.code] = opt;
                                  });
                                },
                                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? activeColor.withValues(alpha: 0.15)
                                        : AppColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                                    border: Border.all(
                                      color: isSelected ? activeColor : AppColors.outlineVariant,
                                      width: isSelected ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        activeIcon,
                                        size: 14,
                                        color: isSelected ? activeColor : AppColors.outline,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        opt,
                                        style: TextStyles.labelSm.copyWith(
                                          color: isSelected ? activeColor : AppColors.onSurfaceVariant,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // 6. Test Verification Section
            _buildSpecializedTestCard(),
            const SizedBox(height: 28),

            // 7. Proceed Button
            CustomButton(
              text: 'Save & Proceed to Overall Condition (Step 2 of 2)',
              icon: Icons.assignment_turned_in_outlined,
              onPressed: () {
                debugPrint('Evaluated $_loadTestKg kg on ${_activeTemplate!.name}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${_activeTemplate!.name} checklist evaluated successfully!'),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pushNamed(context, AppRoutes.officerOverallCondition);
              },
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentificationSection() {
    final fields = _activeTemplate!.identificationFields;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: ExpansionTile(
        initiallyExpanded: true,
        tilePadding: EdgeInsets.zero,
        title: Row(
          children: [
            const Icon(Icons.assignment_outlined, size: 20, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'Equipment Technical Specs',
              style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        subtitle: Text(
          '${fields.length} editable specification fields from audit sheet',
          style: TextStyles.bodySm.copyWith(color: AppColors.outline),
        ),
        children: [
          const Divider(),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 550;
              if (isWide) {
                final List<Widget> pairedRows = [];
                for (int i = 0; i < fields.length; i += 2) {
                  final field1 = fields[i];
                  final hasSecond = i + 1 < fields.length;
                  final field2 = hasSecond ? fields[i + 1] : null;

                  pairedRows.add(
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildIdentificationFieldInput(field1)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: field2 != null
                                ? _buildIdentificationFieldInput(field2)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(children: pairedRows);
              } else {
                return Column(
                  children: fields.map((field) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14.0),
                      child: _buildIdentificationFieldInput(field),
                    );
                  }).toList(),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIdentificationFieldInput(TemplateFieldEntity field) {
    final hasOptions = field.type == 'select' && field.options.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                field.code,
                style: TextStyles.monoSm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                field.label,
                style: TextStyles.labelMd.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (hasOptions)
          DropdownButtonFormField<String>(
            key: ValueKey('${_activeTemplate!.id}_${field.code}'),
            initialValue: _identificationValues[field.code],
            hint: Text(
              field.hint ?? 'Select ${field.label}',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
              overflow: TextOverflow.ellipsis,
            ),
            isExpanded: true,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
            items: field.options.map((opt) {
              return DropdownMenuItem(
                value: opt,
                child: Text(opt, style: TextStyles.bodySm, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() => _identificationValues[field.code] = val);
              }
            },
          )
        else
          TextFormField(
            key: ValueKey('${_activeTemplate!.id}_${field.code}'),
            initialValue: _identificationValues[field.code],
            keyboardType: field.type == 'number' ? TextInputType.number : TextInputType.text,
            style: TextStyles.bodySm,
            decoration: InputDecoration(
              isDense: true,
              hintText: field.hint ?? 'Enter ${field.label}',
              hintStyle: TextStyles.bodySm.copyWith(color: AppColors.outline),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
            onChanged: (val) => _identificationValues[field.code] = val,
          ),
      ],
    );
  }

  Widget _buildSpecializedTestCard() {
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
          Row(
            children: [
              const Icon(Icons.speed, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Functional & Load Testing',
                style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_activeTemplate!.id == 'TOWER_CRANE_LUFFING_CRANE') ...[
            Row(
              children: [
                Checkbox(
                  value: _visualTestPass,
                  onChanged: (val) => setState(() => _visualTestPass = val ?? true),
                  activeColor: AppColors.primary,
                ),
                Text('Visual Test Verified', style: TextStyles.bodyMd),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: '1250',
                    decoration: const InputDecoration(
                      labelText: 'Load Test (kg)',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => _loadTestKg = val,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    initialValue: '45.0',
                    decoration: const InputDecoration(
                      labelText: 'Radius / Distance (M)',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ] else if (_activeTemplate!.id == 'PASSENGER_MATERIAL_HOIST') ...[
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Load Drop Test'),
                  selected: _dropTestMode == 'Load Test',
                  onSelected: (sel) => setState(() => _dropTestMode = 'Load Test'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('No-Load Drop Test'),
                  selected: _dropTestMode == 'No Load',
                  onSelected: (sel) => setState(() => _dropTestMode = 'No Load'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              initialValue: '2000',
              decoration: const InputDecoration(
                labelText: 'Drop Test Load Weight (kg)',
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              keyboardType: TextInputType.number,
            ),
          ] else ...[
            TextFormField(
              initialValue: '630',
              decoration: const InputDecoration(
                labelText: 'Platform Load Test (kg)',
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ],
      ),
    );
  }
}
