import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/shared/widgets/astha_logo.dart';
import '../bloc/auth_bloc.dart';

class AdminSignupScreen extends StatefulWidget {
  const AdminSignupScreen({super.key});

  @override
  State<AdminSignupScreen> createState() => _AdminSignupScreenState();
}

class _AdminSignupScreenState extends State<AdminSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _employeeCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+91';
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _agreeToTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _employeeCodeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitSignup() {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the enterprise security and data terms.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match. Please re-enter.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<AuthBloc>().add(
          RegisterAdminSubmittedEvent(
            name: _nameController.text.trim(),
            companyName: _companyController.text.trim(),
            employeeCode: _employeeCodeController.text.trim(),
            email: _emailController.text.trim(),
            phone: CountryCodePhoneField.formatWithCode(
              _selectedCountryCode,
              _phoneController.text,
            ),
            password: _passwordController.text,
            termsAccepted: _agreeToTerms,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthRegistrationOtpPendingState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Registration code sent to ${state.email}. Please verify.'),
                backgroundColor: AppColors.primary,
              ),
            );
            Navigator.pushNamed(
              context,
              AppRoutes.otpVerification,
              arguments: {
                'email': state.email,
                'isRegistration': true,
              },
            );
          } else if (state is AuthAuthenticatedState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Admin account created! Welcome ${state.user.name}'),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.adminHome,
              (route) => false,
            );
          } else if (state is AuthErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoadingState;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusScope.of(context).unfocus(),
            child: SafeArea(
              child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.pageMargin, vertical: 8),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand Header
                    Center(
                      child: Column(
                        children: [
                          const AsthaLogo(size: 68),
                          const SizedBox(height: 16),
                          Text(
                            'Admin Registration',
                            style: TextStyles.headlineMd.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Create an enterprise administrator account',
                            style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Registration Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.6)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Administrator Profile', style: TextStyles.titleMd),
                          const SizedBox(height: 16),

                          // Full Name
                          CustomTextField(
                            label: 'Full Name',
                            hint: 'Enter your full name',
                            controller: _nameController,
                            prefixIcon: Icons.person_outline,
                            validator: (val) => InputValidators.validateRequired(val, 'Full Name'),
                          ),
                          const SizedBox(height: 14),

                          // Organization
                          CustomTextField(
                            label: 'Enterprise / Plant Name',
                            hint: 'Enter enterprise / plant name',
                            controller: _companyController,
                            prefixIcon: Icons.business_outlined,
                            validator: (val) => InputValidators.validateRequired(val, 'Enterprise Name'),
                          ),
                          const SizedBox(height: 14),

                          // Employee Code
                          CustomTextField(
                            label: 'Admin Employee / License Code',
                            hint: 'Enter employee / license code',
                            controller: _employeeCodeController,
                            prefixIcon: Icons.badge_outlined,
                            validator: (val) => InputValidators.validateRequired(val, 'Employee Code'),
                          ),
                          const SizedBox(height: 14),

                          // Official Email
                          CustomTextField(
                            label: 'Official Work Email',
                            hint: 'Enter your work email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icons.email_outlined,
                            validator: InputValidators.validateEmail,
                          ),
                          const SizedBox(height: 14),

                          // Phone Number
                          CountryCodePhoneField(
                            label: 'Contact Number',
                            hint: 'Enter your contact number',
                            controller: _phoneController,
                            initialCountryCode: _selectedCountryCode,
                            onCountryChanged: (code) => _selectedCountryCode = code,
                            validator: InputValidators.validatePhone,
                          ),
                          const SizedBox(height: 14),

                          // Password
                          CustomTextField(
                            label: 'Master Password',
                            hint: 'Enter master password',
                            controller: _passwordController,
                            isPassword: true,
                            prefixIcon: Icons.lock_outline,
                            validator: InputValidators.validatePassword,
                          ),
                          const SizedBox(height: 14),

                          // Confirm Password
                          CustomTextField(
                            label: 'Confirm Password',
                            hint: 'Re-enter password',
                            controller: _confirmPasswordController,
                            isPassword: true,
                            prefixIcon: Icons.lock_reset_outlined,
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Please confirm password';
                              if (val != _passwordController.text) return 'Passwords do not match';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Terms Agreement
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: _agreeToTerms,
                                  onChanged: (val) => setState(() => _agreeToTerms = val ?? false),
                                  activeColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'I confirm administrative authority and agree to Astha Engineering Enterprise Security & Audit Terms.',
                                  style: TextStyles.bodySm.copyWith(color: AppColors.outline),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Register Button
                          CustomButton(
                            text: 'Create Admin Account',
                            isLoading: isLoading,
                            icon: Icons.shield_outlined,
                            onPressed: _submitSignup,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Sign In Redirection Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an administrator account? ',
                          style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Sign In',
                            style: TextStyles.titleMd.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      ),
    );
  }
}
