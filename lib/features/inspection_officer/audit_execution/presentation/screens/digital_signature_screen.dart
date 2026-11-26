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

  // Signatures State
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

  // Opens either Full-Screen Signature Screen or Bottom Sheet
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

  void _openSignatureBottomSheet({
    required String title,
    required String signerName,
    required String role,
    required List<Offset?> currentPoints,
    required Function(List<Offset?> points, bool autoSealed) onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _SignatureBottomSheetWidget(
          title: title,
          signerName: signerName,
          role: role,
          initialPoints: currentPoints,
          onSave: (points, autoSealed) {
            onSave(points, autoSealed);
            Navigator.pop(ctx);
          },
          onExpandFullScreen: () {
            Navigator.pop(ctx);
            _openFullScreenSignature(
              title: title,
              signerName: signerName,
              role: role,
              currentPoints: currentPoints,
              onSave: onSave,
            );
          },
        );
      },
    );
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Customer Digital Signature',
                        style: TextStyles.labelMd.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Explicit Fullscreen Button
                          TextButton.icon(
                            onPressed: () {
                              _openFullScreenSignature(
                                title: 'Customer / Site Witness Signature',
                                signerName: _customerNameController.text,
                                role: 'Customer Representative',
                                currentPoints: _customerSignaturePoints,
                                onSave: (points, autoSealed) {
                                  setState(() {
                                    _customerSignaturePoints.clear();
                                    _customerSignaturePoints.addAll(points);
                                    _customerSigned = true;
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
                          if (_customerSigned) ...[
                            const SizedBox(width: 4),
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _customerSignaturePoints.clear();
                                  _customerSigned = false;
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
                    points: _customerSignaturePoints,
                    isSigned: _customerSigned,
                    signerName: _customerNameController.text,
                    roleLabel: 'Customer Representative',
                    onTapToSign: () {
                      _openSignatureBottomSheet(
                        title: 'Customer / Site Witness Signature',
                        signerName: _customerNameController.text,
                        role: 'Customer Representative',
                        currentPoints: _customerSignaturePoints,
                        onSave: (points, autoSealed) {
                          setState(() {
                            _customerSignaturePoints.clear();
                            _customerSignaturePoints.addAll(points);
                            _customerSigned = true;
                          });
                        },
                      );
                    },
                    onDirectDrawUpdate: (newPoints) {
                      setState(() {
                        _customerSignaturePoints.addAll(newPoints);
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Inspector Digital Signature',
                        style: TextStyles.labelMd.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Explicit Fullscreen Button
                          TextButton.icon(
                            onPressed: () {
                              _openFullScreenSignature(
                                title: 'Certified Inspector Signature',
                                signerName: _inspectorNameController.text,
                                role: 'Inspection Officer (Lead Auditor)',
                                currentPoints: _inspectorSignaturePoints,
                                onSave: (points, autoSealed) {
                                  setState(() {
                                    _inspectorSignaturePoints.clear();
                                    _inspectorSignaturePoints.addAll(points);
                                    _inspectorSigned = true;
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
                          if (_inspectorSigned) ...[
                            const SizedBox(width: 4),
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _inspectorSignaturePoints.clear();
                                  _inspectorSigned = false;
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
                    points: _inspectorSignaturePoints,
                    isSigned: _inspectorSigned,
                    signerName: _inspectorNameController.text,
                    roleLabel: 'Inspection Officer (Lead Auditor)',
                    onTapToSign: () {
                      _openSignatureBottomSheet(
                        title: 'Certified Inspector Signature',
                        signerName: _inspectorNameController.text,
                        role: 'Inspection Officer (Lead Auditor)',
                        currentPoints: _inspectorSignaturePoints,
                        onSave: (points, autoSealed) {
                          setState(() {
                            _inspectorSignaturePoints.clear();
                            _inspectorSignaturePoints.addAll(points);
                            _inspectorSigned = true;
                          });
                        },
                      );
                    },
                    onDirectDrawUpdate: (newPoints) {
                      setState(() {
                        _inspectorSignaturePoints.addAll(newPoints);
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
                  if (!_customerSigned || !_inspectorSigned) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please provide signatures for both Customer and Inspector to proceed.'),
                        backgroundColor: AppColors.warning,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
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

  Widget _buildInteractiveSignatureCard({
    required List<Offset?> points,
    required bool isSigned,
    required String signerName,
    required String roleLabel,
    required VoidCallback onTapToSign,
    required Function(List<Offset?>) onDirectDrawUpdate,
  }) {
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
              // In-card direct drawing canvas
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) {
                  onDirectDrawUpdate([details.localPosition]);
                },
                onPanUpdate: (details) {
                  onDirectDrawUpdate([details.localPosition]);
                },
                onPanEnd: (_) {
                  onDirectDrawUpdate([null]);
                },
                child: CustomPaint(
                  painter: _SignaturePainter(points: points),
                  size: Size.infinite,
                ),
              ),

              // Placeholder when not signed: clearly invite clicking to sign
              if (points.isEmpty && !isSigned)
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
                        child: const Icon(Icons.fullscreen, size: 28, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Click to Sign (Full Screen Available)',
                        style: TextStyles.titleMd.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap here to open dedicated full screen canvas',
                        style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                      ),
                    ],
                  ),
                ),

              // Seal stamp when signed without drawn strokes (Auto-Sign mode)
              if (points.isEmpty && isSigned)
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
                        'Full Screen',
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
                          painter: _SignaturePainter(points: _points, strokeWidth: 3.5),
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
// BOTTOM SHEET WIDGET WITH "FULL SCREEN" EXPAND BUTTON
// -------------------------------------------------------------
class _SignatureBottomSheetWidget extends StatefulWidget {
  final String title;
  final String signerName;
  final String role;
  final List<Offset?> initialPoints;
  final Function(List<Offset?> points, bool autoSealed) onSave;
  final VoidCallback onExpandFullScreen;

  const _SignatureBottomSheetWidget({
    required this.title,
    required this.signerName,
    required this.role,
    required this.initialPoints,
    required this.onSave,
    required this.onExpandFullScreen,
  });

  @override
  State<_SignatureBottomSheetWidget> createState() => _SignatureBottomSheetWidgetState();
}

class _SignatureBottomSheetWidgetState extends State<_SignatureBottomSheetWidget> {
  late List<Offset?> _points;
  bool _isAutoSealed = false;

  @override
  void initState() {
    super.initState();
    _points = List.from(widget.initialPoints);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: 14,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Header with FULL SCREEN EXPAND BUTTON
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: TextStyles.titleMd.copyWith(fontWeight: FontWeight.bold)),
                    Text('${widget.signerName} (${widget.role})', style: TextStyles.bodySm.copyWith(color: AppColors.outline)),
                  ],
                ),
              ),
              // Prominent Fullscreen Button
              ElevatedButton.icon(
                onPressed: widget.onExpandFullScreen,
                icon: const Icon(Icons.fullscreen, size: 16),
                label: const Text('Full Screen', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Canvas Container
          Container(
            height: 240,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
              child: Stack(
                children: [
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
                      painter: _SignaturePainter(points: _points),
                      size: Size.infinite,
                    ),
                  ),

                  if (_points.isEmpty && !_isAutoSealed)
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.gesture, size: 36, color: AppColors.primary.withValues(alpha: 0.3)),
                          const SizedBox(height: 6),
                          Text(
                            'Draw signature here with finger or stylus',
                            style: TextStyles.bodySm.copyWith(color: AppColors.outline, fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Or tap "Full Screen" above for bigger canvas',
                            style: TextStyles.monoSm.copyWith(color: AppColors.primary, fontSize: 10),
                          ),
                        ],
                      ),
                    ),

                  if (_points.isEmpty && _isAutoSealed)
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified, size: 36, color: AppColors.success),
                          const SizedBox(height: 6),
                          Text(
                            '~ ${widget.signerName} ~',
                            style: TextStyles.titleLg.copyWith(
                              color: AppColors.primary,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Biometric & Cryptographically Sealed Stamp',
                            style: TextStyles.monoSm.copyWith(color: AppColors.success, fontSize: 11),
                          ),
                        ],
                      ),
                    ),

                  Positioned(
                    bottom: 35,
                    left: 20,
                    right: 20,
                    child: Container(height: 1, color: AppColors.outlineVariant.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Action bar
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _points.clear();
                    _isAutoSealed = false;
                  });
                },
                icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                label: Text('Clear', style: TextStyles.labelSm.copyWith(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _points.clear();
                    _isAutoSealed = true;
                  });
                },
                icon: const Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
                label: Text('Quick Stamp', style: TextStyles.labelSm.copyWith(color: AppColors.primary)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                },
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Confirm Signature'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  final double strokeWidth;

  _SignaturePainter({required this.points, this.strokeWidth = 3.0});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = strokeWidth;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawCircle(points[i]!, strokeWidth / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}
