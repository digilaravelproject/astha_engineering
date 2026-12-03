import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_loader.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/usecases/get_equipment_templates_usecase.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class InspectionChecklistScreen extends StatefulWidget {
  final String? initialTemplateId;
  final String? inspectionId;

  const InspectionChecklistScreen({
    super.key,
    this.initialTemplateId,
    this.inspectionId,
  });

  @override
  State<InspectionChecklistScreen> createState() =>
      _InspectionChecklistScreenState();
}

class _InspectionChecklistScreenState extends State<InspectionChecklistScreen> {
  final GetEquipmentTemplatesUseCase _getTemplatesUseCase =
      sl<GetEquipmentTemplatesUseCase>();
  EquipmentTemplateEntity? _activeTemplate;
  bool _isLoading = true;

  // Stores responses for checkpoints: checkpointCode -> selectedOption (e.g. "3.1" -> "Ok")
  final Map<String, String> _checkpointResponses = {};

  // Stores responses for checkpoints with custom inputs (e.g. "3.35_kg", "3.36", "3.29_val")
  final Map<String, String> _checkpointTextResponses = {};

  // Stores responses for identification specifications: fieldCode -> text value
  final Map<String, String> _identificationValues = {};

  // Additional statutory information
  final TextEditingController _additionalInfoController = TextEditingController();

  // Test values for Tower Crane Type of Test
  String _selectedTestType = ''; // 'visual' or 'load_test'
  bool _visualTestPass = false;
  bool _loadTestChecked = false;
  String _loadTestRadiusM = '';
  String _loadTestKg = '';

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  @override
  void dispose() {
    _additionalInfoController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates() async {
    try {
      final templates = await _getTemplatesUseCase();
      if (!mounted) return;

      final list = List<EquipmentTemplateEntity>.from(templates);
      EquipmentTemplateEntity? matched;
      final targetId = widget.initialTemplateId;
      if (targetId != null && targetId.isNotEmpty) {
        for (final t in list) {
          if (t.id == targetId) {
            matched = t;
            break;
          }
        }
      }
      setState(() {
        _activeTemplate = matched;
        if (matched != null) {
          _initResponsesForTemplate(matched);
        }
        _isLoading = false;
      });
    } catch (e, st) {
      debugPrint('InspectionChecklistScreen _loadTemplates error: $e\n$st');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _initResponsesForTemplate(EquipmentTemplateEntity template) {
    _checkpointResponses.clear();
    _checkpointTextResponses.clear();
    for (final cp in template.checkpoints) {
      if (cp.options.isNotEmpty) {
        _checkpointResponses[cp.code] = cp.options.first;
      }
    }
    // Dropdowns and text fields start empty by default so user explicitly chooses
    _identificationValues.clear();
    _additionalInfoController.clear();
    _selectedTestType = '';
    _visualTestPass = false;
    _loadTestChecked = false;
    _loadTestRadiusM = '';
    _loadTestKg = '';
  }

  Map<String, dynamic> _buildStep1Data() {
    final ident = <String, dynamic>{};
    _identificationValues.forEach((k, v) {
      if (v.trim().isNotEmpty) ident[k] = v.trim();
    });

    final checks = <String, dynamic>{};
    _checkpointResponses.forEach((k, v) {
      if (v.trim().isNotEmpty) {
        final extraWeight = _checkpointTextResponses['${k}_kg']?.trim();
        if (extraWeight != null && extraWeight.isNotEmpty) {
          checks[k] = {'selected': v.trim(), 'weight_kg': num.tryParse(extraWeight) ?? extraWeight};
        } else {
          checks[k] = v.trim();
        }
      }
    });
    _checkpointTextResponses.forEach((k, v) {
      if (!k.endsWith('_kg') && v.trim().isNotEmpty) {
        checks[k] = v.trim();
      }
    });

    final tests = <String, dynamic>{};
    if (_selectedTestType.isNotEmpty) {
      tests['test_selection'] = {
        'id': _selectedTestType,
        if (_selectedTestType == 'load_test' && _loadTestRadiusM.trim().isNotEmpty)
          'radius_distance_m': num.tryParse(_loadTestRadiusM.trim()) ?? _loadTestRadiusM.trim(),
        if (_selectedTestType == 'load_test' && _loadTestKg.trim().isNotEmpty)
          'load_test_weight_kg': num.tryParse(_loadTestKg.trim()) ?? _loadTestKg.trim(),
      };
    }

    final additionalInfo = <String, dynamic>{};
    if (_additionalInfoController.text.trim().isNotEmpty) {
      additionalInfo['notes'] = _additionalInfoController.text.trim();
    }

    return {
      'identification_fields': ident,
      'checkpoints': checks,
      'tests': tests,
      'additional_info': additionalInfo,
    };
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
        subtitle: '${_activeTemplate!.documentCode} • Step 1 of 3',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Document Banner & Completion Progress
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusSm,
                          ),
                        ),
                        child: Text(
                          _activeTemplate!.documentCode,
                          style: TextStyles.monoSm.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        size: 16,
                        color: AppColors.primaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Total $totalItems Checkpoints • $completedItems Evaluated',
                        style: TextStyles.bodySm.copyWith(
                          color: AppColors.primaryContainer,
                        ),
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
                final currentVal = _checkpointResponses[cp.code] ??
                    (cp.options.isNotEmpty ? cp.options.first : '');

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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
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
                            child: RichText(
                              text: TextSpan(
                                text: cp.title,
                                style: TextStyles.titleMd.copyWith(
                                  fontSize: 14,
                                ),
                                children: [
                                  if (cp.isRequired)
                                    const TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        color: AppColors.error,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (cp.inputType == 'text') ...[
                        CustomTextField(
                          label: '',
                          hint: cp.inputHint ??
                              'Enter report reference or details',
                          initialValue: _checkpointTextResponses[cp.code],
                          onChanged: (val) =>
                              _checkpointTextResponses[cp.code] = val,
                        ),
                      ] else if (cp.inputType == 'drop_test') ...[
                        Row(
                          children: cp.options.map((opt) {
                            final isSelected = currentVal == opt;
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _checkpointResponses[cp.code] = opt;
                                    });
                                  },
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.radiusSm),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                              .withValues(alpha: 0.15)
                                          : AppColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(
                                          AppSizes.radiusSm),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.outlineVariant,
                                        width: isSelected ? 1.5 : 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.check_box
                                              : Icons.check_box_outline_blank,
                                          size: 16,
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.outline,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          opt,
                                          style: TextStyles.labelSm.copyWith(
                                            color: isSelected
                                                ? AppColors.primary
                                                : AppColors.onSurfaceVariant,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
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
                        const SizedBox(height: 10),
                        CustomTextField(
                          label: '',
                          hint: cp.inputHint ?? 'Drop test weight in kg',
                          initialValue:
                              _checkpointTextResponses['${cp.code}_kg'],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          suffix: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Text(
                              cp.unit ?? 'kg',
                              style: TextStyles.labelMd.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          onChanged: (val) =>
                              _checkpointTextResponses['${cp.code}_kg'] = val,
                        ),
                      ] else if (cp.inputType == 'number') ...[
                        if (cp.options.isNotEmpty) ...[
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        _checkpointResponses[cp.code] = opt;
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusSm,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? activeColor
                                                .withValues(alpha: 0.15)
                                            : AppColors.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(
                                          AppSizes.radiusSm,
                                        ),
                                        border: Border.all(
                                          color: isSelected
                                              ? activeColor
                                              : AppColors.outlineVariant,
                                          width: isSelected ? 1.5 : 1.0,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                          MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            activeIcon,
                                            size: 14,
                                            color: isSelected
                                                ? activeColor
                                                : AppColors.outline,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            opt,
                                            style: TextStyles.labelSm.copyWith(
                                              color: isSelected
                                                  ? activeColor
                                                  : AppColors
                                                      .onSurfaceVariant,
                                              fontWeight: isSelected
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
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
                          const SizedBox(height: 10),
                        ],
                        CustomTextField(
                          label: '',
                          hint: cp.inputHint ??
                              'Enter load test in kg',
                          initialValue:
                              _checkpointTextResponses['${cp.code}_val'],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          suffix: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Text(
                              cp.unit ?? 'kg',
                              style: TextStyles.labelMd.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          onChanged: (val) =>
                              _checkpointTextResponses['${cp.code}_val'] = val,
                        ),
                      ] else if (cp.options.isNotEmpty) ...[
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _checkpointResponses[cp.code] = opt;
                                  });
                                },
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusSm,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? activeColor.withValues(alpha: 0.15)
                                        : AppColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusSm,
                                    ),
                                    border: Border.all(
                                      color: isSelected
                                          ? activeColor
                                          : AppColors.outlineVariant,
                                      width: isSelected ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        activeIcon,
                                        size: 14,
                                        color: isSelected
                                            ? activeColor
                                            : AppColors.outline,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        opt,
                                        style: TextStyles.labelSm.copyWith(
                                          color: isSelected
                                              ? activeColor
                                              : AppColors.onSurfaceVariant,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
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
                  ],
                ),
              );
            },
          ),

            // Additional Statutory Information Section (e.g. for Hoist & Cradles)
            if (_activeTemplate!.additionalInfo.isNotEmpty) ...[
              const SizedBox(height: 16),
              ..._activeTemplate!.additionalInfo.map((field) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(AppSizes.gutterLg),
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
                          const Icon(
                            Icons.note_alt_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: field.label,
                                style: TextStyles.titleMd.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppColors.onSurface,
                                ),
                                children: [
                                  if (field.isRequired)
                                    const TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        color: AppColors.error,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        label: '',
                        controller: _additionalInfoController,
                        maxLines: 3,
                        hint: field.hint ??
                            'Enter any additional site observations or notes...',
                        isRequired: field.isRequired,
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 20),

            // 6. Test Verification Section
            _buildSpecializedTestCard(),
            const SizedBox(height: 28),

            // 7. Proceed Button
            CustomButton(
              text: 'Save & Proceed to Overall Condition (Step 2 of 3)',
              icon: Icons.assignment_turned_in_outlined,
              onPressed: () {
                debugPrint(
                  'Evaluated $_loadTestKg kg on ${_activeTemplate!.name}',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${_activeTemplate!.name} checklist evaluated successfully!',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pushNamed(
                  context,
                  AppRoutes.officerOverallCondition,
                  arguments: {
                    'template': _activeTemplate,
                    'inspectionId': widget.inspectionId ?? '',
                    'step1Data': _buildStep1Data(),
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentificationSection() {
    final fields = _activeTemplate!.identificationFields;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.gutterLg),
      padding: const EdgeInsets.all(AppSizes.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(top: 8),
          title: Row(
            children: [
              const Icon(
                Icons.precision_manufacturing_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Equipment Technical Specs',
                  style: TextStyles.titleMd.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  '${fields.length} Specifications',
                  style: TextStyles.labelSm.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              '${fields.length} dynamic specification fields from audit sheet',
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
          ),
          children: [
            const Divider(height: 1),
            const SizedBox(height: 14),
            ...fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildIdentificationFieldInput(field),
              );
            }),
          ],
        ),
      ),
    );
  }

  TextInputType _resolveKeyboardType(TemplateFieldEntity field) {
    final kType = (field.inputType ?? field.keyboardType ?? field.type).toLowerCase();
    switch (kType) {
      case 'number':
      case 'numeric':
      case 'decimal':
        return const TextInputType.numberWithOptions(
          decimal: true,
          signed: false,
        );
      case 'phone':
      case 'tel':
      case 'mobile':
        return TextInputType.phone;
      case 'date':
      case 'datetime':
        return TextInputType.datetime;
      case 'email':
        return TextInputType.emailAddress;
      case 'multiline':
        return TextInputType.multiline;
      default:
        return TextInputType.text;
    }
  }

  Widget _buildIdentificationFieldInput(TemplateFieldEntity field) {
    final hasOptions = field.type == 'select' && field.options.isNotEmpty;
    final labelText = '${field.code}  ${field.label}';
    final isDateField =
        (field.keyboardType ?? field.type).toLowerCase() == 'date';

    if (hasOptions) {
      final currentValue = _identificationValues[field.code];
      final validValue =
          (currentValue != null && field.options.contains(currentValue))
          ? currentValue
          : null;
      final isSelected = validValue != null;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: labelText,
                    style: TextStyles.labelMd.copyWith(
                      color: AppColors.onSurface,
                    ),
                    children: [
                      if (field.isRequired)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isSelected)
                InkWell(
                  onTap: () =>
                      setState(() => _identificationValues.remove(field.code)),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Text(
                      'Clear',
                      style: TextStyles.labelSm.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            key: ValueKey(
              '${_activeTemplate!.id}_${field.code}_${validValue ?? 'empty'}',
            ),
            initialValue: validValue,
            hint: Text(
              field.hint ?? 'Select ${field.label}',
              style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
              overflow: TextOverflow.ellipsis,
            ),
            isExpanded: true,
            style: TextStyles.bodyMd.copyWith(
              color: isSelected ? AppColors.primary : AppColors.onSurface,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: isSelected ? AppColors.primary : AppColors.outline,
            ),
            dropdownColor: AppColors.surface,
            decoration: InputDecoration(
              filled: true,
              fillColor: isSelected
                  ? AppColors.primary.withValues(alpha: 0.04)
                  : AppColors.surface,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.outlineVariant,
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2.0,
                ),
              ),
            ),
            items: field.options.map((opt) {
              final isItemChosen = opt == validValue;
              return DropdownMenuItem(
                value: opt,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        opt,
                        style: TextStyles.bodyMd.copyWith(
                          color: isItemChosen
                              ? AppColors.primary
                              : AppColors.onSurface,
                          fontWeight: isItemChosen
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isItemChosen)
                      const Icon(
                        Icons.check_circle,
                        size: 18,
                        color: AppColors.primary,
                      ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() => _identificationValues[field.code] = val);
              }
            },
          ),
        ],
      );
    }

    final isPhoneField =
        (field.inputType ?? field.type).toLowerCase() == 'phone' ||
        (field.inputType ?? field.type).toLowerCase() == 'tel' ||
        (field.inputType ?? field.type).toLowerCase() == 'mobile';

    if (isPhoneField) {
      return CountryCodePhoneField(
        key: ValueKey(
          '${_activeTemplate!.id}_${field.code}_${_identificationValues[field.code] ?? 'empty'}',
        ),
        label: labelText,
        isRequired: field.isRequired,
        hint: field.hint ?? 'Enter ${field.label}',
        initialValue: _identificationValues[field.code],
        onChanged: (val) {
          _identificationValues[field.code] = val;
        },
      );
    }

    return CustomTextField(
      key: ValueKey(
        '${_activeTemplate!.id}_${field.code}_${_identificationValues[field.code] ?? 'empty'}',
      ),
      label: labelText,
      isRequired: field.isRequired,
      hint: field.hint ?? 'Enter ${field.label}',
      initialValue: _identificationValues[field.code],
      keyboardType: _resolveKeyboardType(field),
      suffix: isDateField
          ? IconButton(
              icon: const Icon(
                Icons.calendar_month,
                color: AppColors.primary,
                size: 20,
              ),
              onPressed: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: now,
                  firstDate: DateTime(1990),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  final formatted =
                      '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                  setState(() => _identificationValues[field.code] = formatted);
                }
              },
            )
          : null,
      onChanged: (val) {
        _identificationValues[field.code] = val;
      },
    );
  }

  Widget _buildSpecializedTestCard() {
    if (_activeTemplate == null || _activeTemplate!.tests.isEmpty) {
      return const SizedBox.shrink();
    }

    final bool isSingleSelection =
        _activeTemplate!.testSelectionMode != 'multiple';

    final bool isVisualSelected = isSingleSelection
        ? _selectedTestType == 'visual'
        : _visualTestPass;
    final bool isLoadTestSelected = isSingleSelection
        ? _selectedTestType == 'load_test'
        : _loadTestChecked;

    return Container(
      padding: const EdgeInsets.all(AppSizes.gutterLg),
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
              Expanded(
                child: Text(
                  'Type of Test',
                  style: TextStyles.titleMd.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isSingleSelection ? 'Single Choice' : 'Multi Choice',
                  style: TextStyles.monoSm.copyWith(
                    fontSize: 10,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Option 1: Visual.
              InkWell(
                onTap: () {
                  setState(() {
                    if (isSingleSelection) {
                      _selectedTestType = 'visual';
                      _visualTestPass = true;
                      _loadTestChecked = false;
                    } else {
                      _visualTestPass = !_visualTestPass;
                    }
                  });
                },
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isVisualSelected
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: isVisualSelected
                          ? AppColors.primary
                          : AppColors.outlineVariant,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isVisualSelected
                            ? (isSingleSelection
                                ? Icons.radio_button_checked
                                : Icons.check_box)
                            : (isSingleSelection
                                ? Icons.radio_button_unchecked
                                : Icons.check_box_outline_blank),
                        size: 18,
                        color: isVisualSelected
                            ? AppColors.primary
                            : AppColors.outline,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Visual.',
                        style: TextStyles.titleMd.copyWith(
                          fontSize: 15,
                          fontWeight: isVisualSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isVisualSelected
                              ? AppColors.primary
                              : AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Option 2: Load Test
              InkWell(
                onTap: () {
                  setState(() {
                    if (isSingleSelection) {
                      _selectedTestType = 'load_test';
                      _loadTestChecked = true;
                      _visualTestPass = false;
                    } else {
                      _loadTestChecked = !_loadTestChecked;
                    }
                  });
                },
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isLoadTestSelected
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: isLoadTestSelected
                          ? AppColors.primary
                          : AppColors.outlineVariant,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isLoadTestSelected
                            ? (isSingleSelection
                                ? Icons.radio_button_checked
                                : Icons.check_box)
                            : (isSingleSelection
                                ? Icons.radio_button_unchecked
                                : Icons.check_box_outline_blank),
                        size: 18,
                        color: isLoadTestSelected
                            ? AppColors.primary
                            : AppColors.outline,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Load Test',
                        style: TextStyles.titleMd.copyWith(
                          fontSize: 15,
                          fontWeight: isLoadTestSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isLoadTestSelected
                              ? AppColors.primary
                              : AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (isLoadTestSelected) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Radius / Distance',
                    hint: 'Enter radius / distance',
                    initialValue: _loadTestRadiusM,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    suffix: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Text(
                        'M',
                        style: TextStyles.labelMd.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onChanged: (val) => _loadTestRadiusM = val,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    label: 'Load Weight',
                    hint: 'Enter load weight',
                    initialValue: _loadTestKg,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    suffix: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Text(
                        'kg',
                        style: TextStyles.labelMd.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onChanged: (val) => _loadTestKg = val,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
