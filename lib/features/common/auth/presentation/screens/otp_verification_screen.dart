import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import '../bloc/auth_bloc.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final bool isRegistration;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.isRegistration = false,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  void _verify() {
    if (_otp.length == 4) {
      context.read<AuthBloc>().add(
            OtpSubmittedEvent(email: widget.email, otp: _otp),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpVerifiedState) {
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
              arguments: widget.email,
            );
          }
        } else if (state is AuthErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.isRegistration ? 'Verify Admin Email' : 'Verify Code',
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isRegistration ? 'Email Verification' : 'Enter 4-Digit Code',
                  style: TextStyles.headlineMd.copyWith(color: AppColors.onSurface),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.isRegistration
                      ? 'An activation code has been sent to your work email: ${widget.email}. (Demo Code: 1234)'
                      : 'A verification code has been sent to ${widget.email}. (Demo code: 1234)',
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
                      text: widget.isRegistration ? 'Verify & Activate Account' : 'Verify Code',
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
                    onPressed: () {
                      context.read<AuthBloc>().add(
                            ForgotPasswordSubmittedEvent(email: widget.email),
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Verification code resent to ${widget.email}'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 18, color: AppColors.primary),
                    label: Text(
                      'Resend Code to Email',
                      style: TextStyles.labelMd.copyWith(
                        color: AppColors.primary,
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
