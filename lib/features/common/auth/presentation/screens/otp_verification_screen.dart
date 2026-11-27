import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_constants.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import '../bloc/auth_bloc.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final bool isRegistration;
  final bool isEmailLogin;
  final int initialResendSeconds;
  final String? initialDebugOtp;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.isRegistration = false,
    this.isEmailLogin = false,
    this.initialResendSeconds = 60,
    this.initialDebugOtp,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  Timer? _resendTimer;
  int _secondsRemaining = 0;
  String? _debugOtp;

  @override
  void initState() {
    super.initState();
    _debugOtp = AppConstants.showDebugOtp ? widget.initialDebugOtp : null;
    _startResendTimer(widget.initialResendSeconds);
  }

  void _startResendTimer(int seconds) {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = seconds);
    if (seconds <= 0) return;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  void _fillDebugOtp() {
    final code = _debugOtp;
    if (code == null || code.length < 4) return;
    for (int i = 0; i < 4; i++) {
      _controllers[i].text = code[i];
    }
    _focusNodes.last.requestFocus();
    setState(() {});
  }

  void _verify() {
    if (_otp.length == 4) {
      if (widget.isEmailLogin) {
        context.read<AuthBloc>().add(
              EmailLoginOtpVerifiedEvent(email: widget.email, otp: _otp),
            );
      } else {
        context.read<AuthBloc>().add(
              OtpSubmittedEvent(email: widget.email, otp: _otp),
            );
      }
    }
  }

  void _resendCode() {
    if (_secondsRemaining > 0) return;
    if (widget.isEmailLogin) {
      context.read<AuthBloc>().add(ResendEmailLoginOtpEvent(email: widget.email));
    } else {
      context.read<AuthBloc>().add(ResendPasswordOtpEvent(email: widget.email));
    }
  }

  @override
  Widget build(BuildContext context) {
    final showDebugBanner =
        AppConstants.showDebugOtp && (_debugOtp != null && _debugOtp!.isNotEmpty);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
        if (!isCurrent) return;

        if (state is AuthAuthenticatedState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome ${state.user.name}'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            state.user.role.homeRoute,
            (route) => false,
          );
        } else if (state is AuthOtpVerifiedState) {
          if (widget.isRegistration) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Admin account verified successfully! Welcome to Astha Engineering.'),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.adminHome,
              (route) => false,
            );
          } else {
            Navigator.pushNamed(
              context,
              AppRoutes.resetPassword,
              arguments: {
                'email': widget.email,
                'resetToken': state.resetToken,
              },
            );
          }
        } else if (state is AuthOtpSentState) {
          setState(() {
            if (AppConstants.showDebugOtp && (state.debugOtp?.isNotEmpty ?? false)) {
              _debugOtp = state.debugOtp;
            }
          });
          _startResendTimer(state.resendAfterSeconds);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification code resent to ${state.email}'),
              backgroundColor: AppColors.primary,
            ),
          );
        } else if (state is AuthErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.isEmailLogin
              ? 'Email OTP Sign In'
              : (widget.isRegistration ? 'Verify Admin Email' : 'Verify Code'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showDebugBanner) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bug_report_outlined, size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Debug OTP: $_debugOtp',
                              style: TextStyles.titleMd.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: _fillDebugOtp,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Fill OTP',
                            style: TextStyles.labelMd.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  widget.isRegistration ? 'Email Verification' : 'Enter 4-Digit Code',
                  style: TextStyles.headlineMd.copyWith(color: AppColors.onSurface),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.isRegistration
                      ? 'An activation code has been sent to your work email: ${widget.email}.'
                      : 'A 4-digit verification code has been sent to ${widget.email}.',
                  style: TextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 32),

                // 4-box OTP input
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(4, (index) {
                    return SizedBox(
                      width: 58,
                      height: 58,
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: TextStyles.headlineLg.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                            borderSide: const BorderSide(color: AppColors.outlineVariant),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                            borderSide: const BorderSide(color: AppColors.secondary, width: 2),
                          ),
                        ),
                        onChanged: (val) {
                          if (val.isNotEmpty && index < 3) {
                            _focusNodes[index + 1].requestFocus();
                          } else if (val.isEmpty && index > 0) {
                            _focusNodes[index - 1].requestFocus();
                          }
                          if (_otp.length == 4) {
                            _verify();
                          }
                        },
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 32),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return CustomButton(
                      text: widget.isEmailLogin
                          ? 'Verify & Sign In'
                          : (widget.isRegistration ? 'Verify & Activate Account' : 'Verify Code'),
                      icon: Icons.check_circle_outline,
                      isLoading: state is AuthLoadingState,
                      onPressed: _verify,
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Resend OTP Action
                Center(
                  child: TextButton.icon(
                    onPressed: _secondsRemaining > 0 ? null : _resendCode,
                    icon: Icon(
                      Icons.refresh,
                      size: 18,
                      color: _secondsRemaining > 0 ? AppColors.outline : AppColors.primary,
                    ),
                    label: Text(
                      _secondsRemaining > 0
                          ? 'Resend Code in ${_secondsRemaining}s'
                          : 'Resend Code to Email',
                      style: TextStyles.labelMd.copyWith(
                        color: _secondsRemaining > 0 ? AppColors.outline : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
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
}
