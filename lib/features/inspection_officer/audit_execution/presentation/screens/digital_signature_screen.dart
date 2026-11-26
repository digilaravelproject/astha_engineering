import 'package:flutter/material.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class DigitalSignatureScreen extends StatefulWidget {
  const DigitalSignatureScreen({super.key});

  @override
  State<DigitalSignatureScreen> createState() => _DigitalSignatureScreenState();
}

class _DigitalSignatureScreenState extends State<DigitalSignatureScreen> {
  // Customer / Witness Controllers
  final _customerNameController = TextEditingController(text: 'Anand Sharma');
  final _customerDesignationController = TextEditingController(text: 'Plant Maintenance Lead (EHS)');
  final _customerPhoneController = TextEditingController(text: '+91 98221 00456');

  // Inspector / Officer Controllers
  final _inspectorNameController = TextEditingController(text: 'Rajesh Nair');
  final _inspectorIdController = TextEditingController(text: 'ASLE-OFF-018 • Senior Safety Auditor');
  final _auditDateController = TextEditingController(
    text: '27 Nov 2026, 01:25 AM IST (GPS Locked)',
  );

  // Digital Signature strokes
  final List<Offset?> _customerSignaturePoints = [];
  final List<Offset?> _inspectorSignaturePoints = [];

  bool _customerSigned = false;
  bool _inspectorSigned = false;

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerDesignationController.dispose();
    _customerPhoneController.dispose();
    _inspectorNameController.dispose();
    _inspectorIdController.dispose();
    _auditDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: const CustomAppBar(
        title: 'Sign-off & Digital Signatures',
        subtitle: 'Step 3 of 3 • Customer & Inspector Verification',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Customer / Witness Section
              _buildSectionCard(
                title: '1. Customer / Site Witness Endorsement',
                icon: Icons.person_outline,
                badgeLabel: _customerSigned ? 'Signed' : 'Signature Required',
                badgeColor: _customerSigned ? AppColors.success : AppColors.warning,
                children: [
                  CustomTextField(
                    label: 'Witness / Representative Full Name',
                    controller: _customerNameController,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Official Designation & Department',
                    controller: _customerDesignationController,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Mobile Contact Number',
                    controller: _customerPhoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Customer / Witness Digital Signature',
                    style: TextStyles.labelMd.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  _buildSignaturePad(
                    points: _customerSignaturePoints,
                    isSigned: _customerSigned,
                    placeholderText: 'Customer Witness: Sign here on screen',
                    onSignUpdate: (points) {
                      setState(() {
                        _customerSignaturePoints.addAll(points);
                        _customerSigned = true;
                      });
                    },
                    onClear: () {
                      setState(() {
                        _customerSignaturePoints.clear();
                        _customerSigned = false;
                      });
                    },
                    onAdoptSample: () {
                      setState(() {
                        _customerSigned = true;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Inspector / Officer Section
              _buildSectionCard(
                title: '2. Inspection Officer / Auditor Certification',
                icon: Icons.verified_user_outlined,
                badgeLabel: _inspectorSigned ? 'Signed' : 'Signature Required',
                badgeColor: _inspectorSigned ? AppColors.success : AppColors.warning,
                children: [
                  CustomTextField(
                    label: 'Certified Inspector Full Name',
                    controller: _inspectorNameController,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Auditor ID & Certification Credentials',
                    controller: _inspectorIdController,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Audit Timestamp & GPS Location Lock',
                    controller: _auditDateController,
                    enabled: false,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Inspector / Auditor Digital Signature',
                    style: TextStyles.labelMd.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  _buildSignaturePad(
                    points: _inspectorSignaturePoints,
                    isSigned: _inspectorSigned,
                    placeholderText: 'Inspection Officer: Sign here on screen',
                    onSignUpdate: (points) {
                      setState(() {
                        _inspectorSignaturePoints.addAll(points);
                        _inspectorSigned = true;
                      });
                    },
                    onClear: () {
                      setState(() {
                        _inspectorSignaturePoints.clear();
                        _inspectorSigned = false;
                      });
                    },
                    onAdoptSample: () {
                      setState(() {
                        _inspectorSigned = true;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 3. Legal Security Seal Card
              Container(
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
              ),
              const SizedBox(height: 24),

              // 4. Proceed to Summary Button
              CustomButton(
                text: 'Review & Confirm Audit Summary',
                icon: Icons.check_circle_outline,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Both digital signatures recorded successfully!'),
                      backgroundColor: AppColors.success,
                      duration: Duration(milliseconds: 900),
                    ),
                  );
                  Navigator.pushNamed(context, AppRoutes.officerInspectionSummary);
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required String badgeLabel,
    required Color badgeColor,
    required List<Widget> children,
  }) {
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
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold),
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
          ...children,
        ],
      ),
    );
  }

  Widget _buildSignaturePad({
    required List<Offset?> points,
    required bool isSigned,
    required String placeholderText,
    required Function(List<Offset?>) onSignUpdate,
    required VoidCallback onClear,
    required VoidCallback onAdoptSample,
  }) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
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
            // Interactive drawing canvas
            GestureDetector(
              onPanUpdate: (details) {
                final RenderBox renderBox = context.findRenderObject() as RenderBox;
                final localPos = renderBox.globalToLocal(details.globalPosition);
                onSignUpdate([localPos]);
              },
              onPanEnd: (details) {
                onSignUpdate([null]);
              },
              child: CustomPaint(
                painter: _SignaturePainter(points: points),
                size: Size.infinite,
              ),
            ),

            // Hint placeholder when empty and not signed
            if (points.isEmpty && !isSigned)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.gesture, size: 30, color: AppColors.outline.withValues(alpha: 0.5)),
                    const SizedBox(height: 6),
                    Text(
                      placeholderText,
                      style: TextStyles.bodySm.copyWith(
                        color: AppColors.outline.withValues(alpha: 0.7),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

            // Sample signature stamp when signed without drawing
            if (points.isEmpty && isSigned)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '~ Digitally Verified & Sealed ~',
                      style: TextStyles.titleLg.copyWith(
                        color: AppColors.primary,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Biometric & Cryptographic Hash Verified',
                      style: TextStyles.monoSm.copyWith(color: AppColors.success, fontSize: 11),
                    ),
                  ],
                ),
              ),

            // Quick action controls
            Positioned(
              top: 6,
              right: 6,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isSigned)
                    TextButton.icon(
                      onPressed: onAdoptSample,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.auto_fix_high, size: 14),
                      label: const Text('Auto Sign', style: TextStyle(fontSize: 11)),
                    ),
                  if (isSigned || points.isNotEmpty)
                    TextButton.icon(
                      onPressed: onClear,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.error,
                      ),
                      icon: const Icon(Icons.refresh, size: 14),
                      label: const Text('Clear', style: TextStyle(fontSize: 11)),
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

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  _SignaturePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}
