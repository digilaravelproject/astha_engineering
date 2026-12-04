import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/common/auth/presentation/bloc/auth_bloc.dart';

/// Unified Edit Profile screen for Admin, Officer, and Customer roles.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+91';

  @override
  void initState() {
    super.initState();
    final authBloc = context.read<AuthBloc>();
    final state = authBloc.state;
    final user = state is AuthAuthenticatedState ? state.user : authBloc.currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
          UpdateProfileSubmittedEvent(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: CountryCodePhoneField.formatWithCode(
              _selectedCountryCode,
              _phoneController.text,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
        if (!isCurrent) return;

        if (state is AuthProfileUpdatedState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state is AuthProfileActionErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: const CustomAppBar(title: 'Edit Profile'),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    label: 'Full Name',
                    hint: 'Enter your full name',
                    controller: _nameController,
                    prefixIcon: Icons.person_outline,
                    validator: (val) => InputValidators.validateRequired(val, 'Name'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Email Address',
                    hint: 'Enter your email',
                    controller: _emailController,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    enabled: (context.read<AuthBloc>().currentUser?.role)
                            ?.toString()
                            .toLowerCase()
                            .contains('admin') ??
                        false,
                    validator: InputValidators.validateEmail,
                  ),
                  const SizedBox(height: 16),
                  CountryCodePhoneField(
                    label: 'Phone Number',
                    hint: 'Enter phone number',
                    controller: _phoneController,
                    initialCountryCode: _selectedCountryCode,
                    onCountryChanged: (code) => _selectedCountryCode = code,
                    validator: InputValidators.validatePhone,
                  ),
                  const SizedBox(height: 32),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Save Changes',
                        icon: Icons.check,
                        isLoading: state is AuthProfileUpdatingState,
                        onPressed: _submit,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Backward compatibility typedef
typedef EditAdminProfileScreen = EditProfileScreen;
