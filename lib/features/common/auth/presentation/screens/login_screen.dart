import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_strings.dart';
import 'package:astha_engineering/core/services/token_manager.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/routes/app_routes.dart';
import 'package:astha_engineering/shared/models/user_role.dart';
import 'package:astha_engineering/shared/widgets/astha_logo.dart';
import '../bloc/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.admin;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    final saved = await TokenManager.getRememberedCredentials();
    if (!mounted || saved == null) return;
    setState(() {
      _emailController.text = saved.email;
      _passwordController.text = saved.password;
      _selectedRole = UserRole.fromCode(saved.roleCode);
      _rememberMe = true;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRoleChanged(UserRole role) {
    setState(() {
      _selectedRole = role;
    });
  }

  void _submitLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
            LoginSubmittedEvent(
              email: _emailController.text.trim(),
              password: _passwordController.text,
              role: _selectedRole,
              rememberMe: _rememberMe,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
        if (!isCurrent) return;

        if (state is AuthAuthenticatedState) {
          Navigator.pushReplacementNamed(context, state.user.role.homeRoute);
        } else if (state is AuthErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Simple Center Logo & Title
                      const Center(child: AsthaLogo(size: 72)),
                      const SizedBox(height: 16),
                      Text(
                        'Astha Engineering',
                        style: TextStyles.headlineLg.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sign in to your account',
                        style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),

                      // Clean Role Selector
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _buildRoleTab(UserRole.admin, UserRole.admin.tabLabel, Icons.shield_outlined),
                            _buildRoleTab(UserRole.inspectionOfficer, UserRole.inspectionOfficer.tabLabel, Icons.engineering_outlined),
                            _buildRoleTab(UserRole.customer, UserRole.customer.tabLabel, Icons.business_outlined),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Email Field
                      CustomTextField(
                        label: 'Email',
                        hint: 'Enter your email',
                        controller: _emailController,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: InputValidators.validateEmail,
                      ),
                      const SizedBox(height: 16),

                      // Password Field
                      CustomTextField(
                        label: 'Password',
                        hint: 'Enter your password',
                        controller: _passwordController,
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                        validator: InputValidators.validatePassword,
                      ),
                      const SizedBox(height: 12),

                      // Remember Me & Forgot Password
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: _rememberMe,
                                  onChanged: (val) {
                                    final checked = val ?? false;
                                    setState(() => _rememberMe = checked);
                                    if (!checked) {
                                      TokenManager.clearRememberedCredentials();
                                    }
                                  },
                                  activeColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Remember me',
                                style: TextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () => Navigator.pushNamed(context, AppRoutes.forgotPassword),
                            child: Text(
                              'Forgot Password?',
                              style: TextStyles.labelSm.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Sign In Button
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CustomButton(
                                text: 'Sign In',
                                isLoading: state is AuthLoadingState,
                                onPressed: _submitLogin,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Expanded(child: Divider(color: AppColors.outlineVariant)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      'OR',
                                      style: TextStyles.labelSm.copyWith(
                                        color: AppColors.outline,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const Expanded(child: Divider(color: AppColors.outlineVariant)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                text: 'Sign In with Email OTP',
                                icon: Icons.mark_email_read_outlined,
                                variant: ButtonVariant.outline,
                                onPressed: state is AuthLoadingState
                                    ? null
                                    : () => Navigator.pushNamed(context, AppRoutes.emailLogin),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Sign Up Option for Admin
                      if (AppStrings.showSignupOption &&
                          _selectedRole == UserRole.admin) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an admin account? ",
                              style: TextStyles.bodyMd.copyWith(color: AppColors.outline),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, AppRoutes.adminSignup),
                              child: Text(
                                'Sign Up',
                                style: TextStyles.titleMd.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleTab(UserRole role, String label, IconData icon) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onRoleChanged(role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? AppColors.primary : AppColors.outline,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyles.labelSm.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.outline,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
