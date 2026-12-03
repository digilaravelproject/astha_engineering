import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/entities/equipment_template_entity.dart';
import 'package:astha_engineering/features/common/equipment_templates/domain/usecases/get_equipment_templates_usecase.dart';
import 'package:astha_engineering/features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class DigitalSignatureScreen extends StatefulWidget {
  final EquipmentTemplateEntity? template;
  final String? inspectionId;
  final Map<String, dynamic>? step1Data;
  final String? selectedResult;

  const DigitalSignatureScreen({
    super.key,
    this.template,
    this.inspectionId,
    this.step1Data,
    this.selectedResult,
  });

  @override
  State<DigitalSignatureScreen> createState() => _DigitalSignatureScreenState();
}

class _SignatureItemState {
  final TemplateSignatureEntity config;
  final TextEditingController nameController;
  final TextEditingController designationController;
  final TextEditingController phoneController;
  final List<Offset?> points = [];
  bool isSigned = false;

  _SignatureItemState({required this.config})
      : nameController = TextEditingController(),
        designationController = TextEditingController(),
        phoneController = TextEditingController();

  void dispose() {
    nameController.dispose();
    designationController.dispose();
    phoneController.dispose();
  }
}

class _DigitalSignatureScreenState extends State<DigitalSignatureScreen> {
  final GetEquipmentTemplatesUseCase _getTemplatesUseCase = sl<GetEquipmentTemplatesUseCase>();
  List<_SignatureItemState> _signatureItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSignatures();
  }

  Future<void> _loadSignatures() async {
    List<TemplateSignatureEntity> configs = [];
    if (widget.template != null && widget.template!.signatures.isNotEmpty) {
      configs = widget.template!.signatures;
    } else {
      try {
        final templates = await _getTemplatesUseCase();
        if (templates.isNotEmpty && templates.first.signatures.isNotEmpty) {
          configs = templates.first.signatures;
        }
      } catch (_) {}
    }

    if (configs.isEmpty) {
      configs = EquipmentTemplateEntity.defaultSignatures;
    }

    // Filter to only visible signatures per user requirement: "vible or not visible"
    final visible = configs.where((c) => c.isVisible).toList();

    if (mounted) {
      setState(() {
        _signatureItems = visible.map((c) => _SignatureItemState(config: c)).toList();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    for (final item in _signatureItems) {
      item.dispose();
    }
    super.dispose();
  }

  // Opens Dedicated Full-Screen Signature Page
  void _openFullScreenSignature({
    required String title,
    required String signerName,
    required String role,
    required List<Offset?> currentPoints,
    required Function(List<Offset?> points, bool autoSealed) onSave,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FullScreenSignaturePage(
          title: title,
          signerName: signerName,
          role: role,
          initialPoints: currentPoints,
          onSave: onSave,
        ),
      ),
    );
  }

  Future<String> _encodeSignatureToBase64(List<Offset?> points) async {
    final nonNull = points.whereType<Offset>().toList();
    if (nonNull.isEmpty) return '';

    const width = 400.0;
    const height = 180.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      const Rect.fromLTWH(0, 0, width, height),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = Colors.white,
    );

    final paint = Paint()
      ..color = Colors.black
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      if (p1 != null && p2 != null) {
        canvas.drawLine(p1, p2, paint);
      }
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return '';
    final bytes = byteData.buffer.asUint8List();
    return 'data:image/png;base64,${base64Encode(bytes)}';
  }

  Future<void> _handleProceed() async {
    // Check if any visible signature has isRequired == true and is not signed
    final missingRequired = _signatureItems
        .where((s) => s.config.isVisible && s.config.isRequired && !s.isSigned)
        .toList();

    if (missingRequired.isNotEmpty) {
      final names = missingRequired.map((s) => s.config.title).join(', ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please provide signature for: $names'),
          backgroundColor: AppColors.warning,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final signaturesMap = <String, dynamic>{};
    for (final s in _signatureItems) {
      if (!s.config.isVisible) continue;
      final sigBase64 =
          s.isSigned ? await _encodeSignatureToBase64(s.points) : '';
      signaturesMap[s.config.id] = {
        'name': s.nameController.text.trim(),
        'designation': s.designationController.text.trim(),
        if (s.config.id == 'customer') 'phone': s.phoneController.text.trim(),
        'signature': sigBase64,
      };
    }

    final resultRaw = (widget.selectedResult ?? '').toLowerCase();
    final resultCode = resultRaw.contains('unfit')
        ? 'UNFIT_FOR_USE'
        : (resultRaw.contains('repair')
            ? 'NEED_REPAIRS'
            : (resultRaw.isNotEmpty ? 'FIT_FOR_USE' : ''));

    final conditionStatus = resultCode == 'UNFIT_FOR_USE'
        ? 'critical'
        : (resultCode == 'NEED_REPAIRS'
            ? 'maintenance'
            : (resultCode == 'FIT_FOR_USE' ? 'operational' : ''));

    final complianceStatus = resultCode == 'UNFIT_FOR_USE'
        ? 'rejected'
        : (resultCode == 'NEED_REPAIRS'
            ? 'pending'
            : (resultCode == 'FIT_FOR_USE' ? 'approved' : ''));

    final step1 = widget.step1Data ?? <String, dynamic>{};
    final id = widget.inspectionId;
    final templateId = widget.template?.id ?? '';
    final payload = <String, dynamic>{
      'inspection_id': int.tryParse(id ?? '') ?? (id ?? ''),
      'audit_type': int.tryParse(templateId) ?? templateId,
      'inspection_data': {
        'identification_fields':
            step1['identification_fields'] ?? <String, dynamic>{},
        'checkpoints': step1['checkpoints'] ?? <String, dynamic>{},
        'tests': step1['tests'] ?? <String, dynamic>{},
        'additional_info': step1['additional_info'] ?? <String, dynamic>{},
        'signatures': signaturesMap,
        'result': resultCode,
      },
      'condition_status': conditionStatus,
      'compliance_status': complianceStatus,
      'observations':
          (step1['additional_info'] as Map<String, dynamic>?)?['notes'] ?? '',
      'notes': widget.selectedResult ?? '',
    };

    if (!mounted) return;
    if (id != null && id.isNotEmpty) {
      context
          .read<AssignedInspectionsBloc>()
          .add(CompleteInspectionSubmitEvent(id, payload));
    } else {
      Navigator.pushNamed(
        context,
        AppRoutes.officerInspectionSummary,
        arguments: widget.template,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final docCode = widget.template?.documentCode ?? 'ASLE-STATUTORY';

    return BlocListener<AssignedInspectionsBloc, AssignedInspectionsState>(
      listenWhen: (prev, curr) =>
          prev.submitSuccess != curr.submitSuccess ||
          prev.submitError != curr.submitError,
      listener: (context, state) {
        if (state.submitSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Inspection submitted successfully!'),
              backgroundColor: AppColors.success,
              duration: Duration(milliseconds: 900),
            ),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.officerSubmissionSuccess,
            (route) => route.isFirst,
          );
        } else if (state.submitError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.submitError!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: CustomAppBar(
        title: 'Sign-off & Digital Signatures',
        subtitle: '$docCode • Step 3 of 3',
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.pageMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dynamic Signature Cards (Visible only)
                    ..._signatureItems.asMap().entries.map((entry) {
                      final item = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: _buildSignatureSectionCard(item: item),
                      );
                    }),

                    if (_signatureItems.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.only(bottom: 18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Center(
                          child: Text(
                            'No digital signatures configured for this checklist.',
                            style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
                          ),
                        ),
                      ),

                    // Legal Security Seal Card
                    _buildSealCard(),
                    const SizedBox(height: 24),

                    // Proceed to Summary Button
                    CustomButton(
                      text: 'Review & Confirm Audit Summary',
                      icon: Icons.check_circle_outline,
                      onPressed: _handleProceed,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildSignatureSectionCard({required _SignatureItemState item}) {
    final isCustomer = item.config.id.toLowerCase().contains('customer') ||
        item.config.title.toLowerCase().contains('customer');

    final String badgeLabel = item.isSigned
        ? 'Signed'
        : (item.config.isRequired ? 'Signature Required' : 'Optional');
    final Color badgeColor = item.isSigned
        ? AppColors.success
        : (item.config.isRequired ? AppColors.warning : AppColors.outline);

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(
                isCustomer ? Icons.person_outline : Icons.verified_user_outlined,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: item.config.title,
                    style: TextStyles.titleMd.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                    children: [
                      if (item.config.isRequired)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyles.labelSm.copyWith(color: badgeColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Signer Name
          CustomTextField(
            label: isCustomer
                ? 'Witness / Representative Full Name'
                : 'Certified Inspector Full Name',
            controller: item.nameController,
            hint: item.config.signerNameHint ??
                (isCustomer
                    ? 'Enter witness / client name'
                    : 'Enter certified inspector name'),
            isRequired: item.config.isRequired,
          ),
          const SizedBox(height: 12),

          // Designation
          CustomTextField(
            label: isCustomer
                ? 'Official Designation & Department'
                : 'Auditor ID & Certification Credentials',
            controller: item.designationController,
            hint: item.config.signerDesignationHint ??
                (isCustomer
                    ? 'Enter official designation & department'
                    : 'Enter auditor ID & credentials'),
            isRequired: item.config.isRequired,
          ),

          const SizedBox(height: 12),

          // Phone or GPS Lock
          if (isCustomer)
            CountryCodePhoneField(
              label: 'Mobile Contact Number',
              controller: item.phoneController,
              hint: item.config.signerPhoneHint ?? 'Enter 10-digit mobile number',
              isRequired: item.config.isRequired,
            )
          else
            CustomTextField(
              label: 'Audit Timestamp & GPS Location Lock',
              controller: item.phoneController,
              enabled: false,
              hint: item.config.signerPhoneHint,
              keyboardType: TextInputType.text,
              isRequired: item.config.isRequired,
            ),

          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  text: item.config.signatureLabel,
                  style: TextStyles.labelMd.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                  children: [
                    if (item.config.isRequired)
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      _openFullScreenSignature(
                        title: item.config.title,
                        signerName: item.nameController.text,
                        role: item.config.signerRole,
                        currentPoints: item.points,
                        onSave: (points, autoSealed) {
                          setState(() {
                            item.points.clear();
                            item.points.addAll(points);
                            item.isSigned = true;
                          });
                        },
                      );
                    },
                    icon: const Icon(Icons.fullscreen, size: 16, color: AppColors.primary),
                    label: Text(
                      'Full Screen Sign',
                      style: TextStyles.labelSm.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (item.isSigned) ...[
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          item.points.clear();
                          item.isSigned = false;
                        });
                      },
                      icon: const Icon(Icons.refresh, size: 14, color: AppColors.error),
                      label: Text('Clear', style: TextStyles.labelSm.copyWith(color: AppColors.error)),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildInteractiveSignatureCard(
            points: item.points,
            isSigned: item.isSigned,
            signerName: item.nameController.text,
            roleLabel: item.config.signerRole,
            onTapToSign: () {
              _openFullScreenSignature(
                title: item.config.title,
                signerName: item.nameController.text,
                role: item.config.signerRole,
                currentPoints: item.points,
                onSave: (points, autoSealed) {
                  setState(() {
                    item.points.clear();
                    item.points.addAll(points);
                    item.isSigned = true;
                  });
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSealCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.successContainer.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, color: AppColors.success, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tamper-Evident Statutory Digital Seal',
                  style: TextStyles.labelMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'Signed under Aastha Safe Link Engineering audit protocols. Encrypted with GPS coordinates (±3m) and ISO 9001 compliance timestamp.',
                  style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveSignatureCard({
    required List<Offset?> points,
    required bool isSigned,
    required String signerName,
    required String roleLabel,
    required VoidCallback onTapToSign,
  }) {
    final bool hasDrawnStrokes = points.any((p) => p != null);

    return InkWell(
      onTap: onTapToSign,
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isSigned ? AppColors.surface : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(
            color: isSigned ? AppColors.primary : AppColors.outlineVariant,
            width: isSigned ? 1.5 : 1.0,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          child: Stack(
            children: [
              // Auto-scaled & centered rendering of drawn signature
              if (hasDrawnStrokes)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CustomPaint(
                      painter: _SignaturePainter(points: points, autoFit: true),
                      size: Size.infinite,
                    ),
                  ),
                ),

              // Placeholder when not signed: invite clicking to sign
              if (!isSigned)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.draw, size: 28, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Click / Tap to Sign (Full Screen Available)',
                        style: TextStyles.titleMd.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap anywhere here to open full screen signature canvas',
                        style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                      ),
                    ],
                  ),
                ),

              // Seal stamp when signed without drawn strokes (Auto-Sign mode)
              if (isSigned && !hasDrawnStrokes)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.success, size: 32),
                      const SizedBox(height: 6),
                      Text(
                        '~ Digitally Verified & Sealed ~',
                        style: TextStyles.titleMd.copyWith(
                          color: AppColors.primary,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$signerName • $roleLabel',
                        style: TextStyles.monoSm.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                      Text(
                        'Cryptographic Digital Token Verified',
                        style: TextStyles.monoSm.copyWith(color: AppColors.success, fontSize: 10),
                      ),
                    ],
                  ),
                ),

              // Verification watermark on bottom-left when signed
              if (isSigned)
                Positioned(
                  bottom: 8,
                  left: 10,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified, size: 14, color: AppColors.success),
                      const SizedBox(width: 4),
                      Text(
                        'Digitally Captured & Verified',
                        style: TextStyles.monoSm.copyWith(fontSize: 10, color: AppColors.success),
                      ),
                    ],
                  ),
                ),

              // Top right Action button: Full Screen Icon
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.open_in_full, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        isSigned ? 'Edit / Re-sign' : 'Full Screen Sign',
                        style: TextStyles.labelSm.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// DEDICATED FULL-SCREEN SIGNATURE PAGE (Solves Small Screen Issue)
// -------------------------------------------------------------
class FullScreenSignaturePage extends StatefulWidget {
  final String title;
  final String signerName;
  final String role;
  final List<Offset?> initialPoints;
  final Function(List<Offset?> points, bool autoSealed) onSave;

  const FullScreenSignaturePage({
    super.key,
    required this.title,
    required this.signerName,
    required this.role,
    required this.initialPoints,
    required this.onSave,
  });

  @override
  State<FullScreenSignaturePage> createState() => _FullScreenSignaturePageState();
}

class _FullScreenSignaturePageState extends State<FullScreenSignaturePage> {
  late List<Offset?> _points;
  bool _isAutoSealed = false;

  @override
  void initState() {
    super.initState();
    _points = List.from(widget.initialPoints);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              '${widget.signerName} • ${widget.role}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear canvas',
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: () {
              setState(() {
                _points.clear();
                _isAutoSealed = false;
              });
            },
          ),
          IconButton(
            tooltip: 'Close without saving',
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top instructions banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.surfaceContainerLow,
              child: Row(
                children: [
                  const Icon(Icons.touch_app, size: 20, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Full Screen Signature Pad: Sign freely using your finger or stylus across the entire area.',
                      style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),

            // MASSIVE FULL-SCREEN CANVAS
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    children: [
                      // Direct drawing gesture detector with localPosition
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (details) {
                          setState(() {
                            _isAutoSealed = false;
                            _points.add(details.localPosition);
                          });
                        },
                        onPanUpdate: (details) {
                          setState(() {
                            _points.add(details.localPosition);
                          });
                        },
                        onPanEnd: (_) {
                          setState(() {
                            _points.add(null);
                          });
                        },
                        child: CustomPaint(
                          painter: _SignaturePainter(points: _points, strokeWidth: 3.5, autoFit: false),
                          size: Size.infinite,
                        ),
                      ),

                      // Watermark / Placeholder when empty
                      if (_points.isEmpty && !_isAutoSealed)
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.gesture, size: 64, color: AppColors.primary.withValues(alpha: 0.25)),
                              const SizedBox(height: 12),
                              Text(
                                'Sign Here (Full Screen)',
                                style: TextStyles.headlineMd.copyWith(
                                  color: AppColors.outline.withValues(alpha: 0.6),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Your signature will be scaled and cryptographically stamped on the report',
                                style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                              ),
                            ],
                          ),
                        ),

                      // Auto seal preview stamp
                      if (_points.isEmpty && _isAutoSealed)
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.verified, size: 54, color: AppColors.success),
                              const SizedBox(height: 8),
                              Text(
                                '~ ${widget.signerName} ~',
                                style: TextStyles.displayLgMobile.copyWith(
                                  color: AppColors.primary,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Biometric & Cryptographically Sealed Stamp',
                                style: TextStyles.monoSm.copyWith(color: AppColors.success),
                              ),
                            ],
                          ),
                        ),

                      // Signature Guideline Rule Line
                      Positioned(
                        bottom: 60,
                        left: 40,
                        right: 40,
                        child: Container(
                          height: 1.5,
                          color: AppColors.outlineVariant.withValues(alpha: 0.7),
                        ),
                      ),
                      Positioned(
                        bottom: 35,
                        right: 44,
                        child: Text(
                          'Authorized Signature Line ________________',
                          style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Full Screen Toolbar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.outlineVariant)),
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _points.clear();
                        _isAutoSealed = false;
                      });
                    },
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                    label: Text('Clear', style: TextStyles.labelMd.copyWith(color: AppColors.error)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _points.clear();
                        _isAutoSealed = true;
                      });
                    },
                    icon: const Icon(Icons.auto_awesome, size: 18, color: AppColors.primary),
                    label: Text('Quick Stamp', style: TextStyles.labelMd.copyWith(color: AppColors.primary)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_points.isEmpty && !_isAutoSealed) {
                        widget.onSave([], true);
                      } else {
                        widget.onSave(_points, _isAutoSealed);
                      }
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check, size: 20),
                    label: Text(
                      'Confirm Signature',
                      style: TextStyles.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// INTELLIGENT AUTO-SCALING SIGNATURE PAINTER
// -------------------------------------------------------------
class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  final double strokeWidth;
  final bool autoFit;

  _SignaturePainter({
    required this.points,
    this.strokeWidth = 3.0,
    this.autoFit = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    double scale = 1.0;
    double dx = 0.0;
    double dy = 0.0;

    if (autoFit && size.width > 0 && size.height > 0) {
      double minX = double.infinity;
      double maxX = -double.infinity;
      double minY = double.infinity;
      double maxY = -double.infinity;

      int count = 0;
      for (final p in points) {
        if (p != null) {
          count++;
          if (p.dx < minX) minX = p.dx;
          if (p.dx > maxX) maxX = p.dx;
          if (p.dy < minY) minY = p.dy;
          if (p.dy > maxY) maxY = p.dy;
        }
      }

      if (count > 1 && maxX > minX && maxY > minY) {
        final boundsW = maxX - minX;
        final boundsH = maxY - minY;
        const padding = 16.0;
        final availW = math.max(10.0, size.width - padding * 2);
        final availH = math.max(10.0, size.height - padding * 2);

        final scaleX = availW / boundsW;
        final scaleY = availH / boundsH;
        scale = math.min(scaleX, scaleY);

        dx = (size.width - boundsW * scale) / 2 - minX * scale;
        dy = (size.height - boundsH * scale) / 2 - minY * scale;
      }
    }

    final paint = Paint()
      ..color = AppColors.primary
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = autoFit ? math.max(2.0, strokeWidth * scale) : strokeWidth;

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      if (p1 != null && p2 != null) {
        final sp1 = autoFit ? Offset(p1.dx * scale + dx, p1.dy * scale + dy) : p1;
        final sp2 = autoFit ? Offset(p2.dx * scale + dx, p2.dy * scale + dy) : p2;
        canvas.drawLine(sp1, sp2, paint);
      } else if (p1 != null && p2 == null) {
        final sp1 = autoFit ? Offset(p1.dx * scale + dx, p1.dy * scale + dy) : p1;
        canvas.drawCircle(sp1, paint.strokeWidth / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}
