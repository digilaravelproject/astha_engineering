import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/sites/presentation/bloc/site_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class AddSiteScreen extends StatefulWidget {
  final CustomerEntity? initialCustomer;

  const AddSiteScreen({super.key, this.initialCustomer});

  @override
  State<AddSiteScreen> createState() => _AddSiteScreenState();
}

class _AddSiteScreenState extends State<AddSiteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _siteNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedCountryCode = '+91';
  String? _selectedCustomerId;
  String _selectedCustomerName = '';
  String? _selectedStateId;
  String _selectedStateName = '';
  bool _isActive = true;

  bool get _isCustomerLocked => widget.initialCustomer != null;

  @override
  void initState() {
    super.initState();
    final preselected = widget.initialCustomer;
    if (preselected != null && preselected.id.isNotEmpty) {
      _selectedCustomerId = preselected.id;
      _selectedCustomerName = preselected.name;
    }
    context.read<SiteBloc>().add(const LoadSiteFormOptionsEvent(forceRefresh: true));
  }

  @override
  void dispose() {
    _siteNameController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateOptionalEmail(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return InputValidators.validateEmail(trimmed);
  }

  String? _validateOptionalPhone(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return InputValidators.validatePhone(trimmed);
  }

  String? _validateOptionalNumber(String? val, String label) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (double.tryParse(trimmed) == null) {
      return 'Enter valid $label';
    }
    return null;
  }

  void _saveSite() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final phoneRaw = _phoneController.text.trim();
    final formattedPhone = phoneRaw.isEmpty
        ? ''
        : CountryCodePhoneField.formatWithCode(_selectedCountryCode, phoneRaw);

    final newSite = SiteEntity(
      id: '',
      name: _siteNameController.text.trim(),
      customerId: _selectedCustomerId ?? '',
      customerName: _selectedCustomerName,
      stateId: _selectedStateId ?? '',
      state: _selectedStateName,
      address: _addressController.text.trim(),
      email: _emailController.text.trim(),
      phone: formattedPhone,
      additionalContactDetails: _notesController.text.trim(),
      latitude: double.tryParse(_latController.text.trim()),
      longitude: double.tryParse(_lngController.text.trim()),
      status: _isActive ? 'active' : 'inactive',
      isActive: _isActive,
    );

    context.read<SiteBloc>().add(CreateSiteSubmitEvent(newSite));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SiteBloc, SiteState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == SiteActionType.create,
      listener: (context, state) {
        if (state.actionStatus == SiteActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Site registered successfully!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true);
        } else if (state.actionStatus == SiteActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to create site.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.isSubmitting && state.actionType == SiteActionType.create;
        final customers = List<CustomerEntity>.from(state.customerOptions);
        final lockedCustomer = widget.initialCustomer;
        if (lockedCustomer != null &&
            lockedCustomer.id.isNotEmpty &&
            !customers.any((c) => c.id == lockedCustomer.id)) {
          customers.insert(0, lockedCustomer);
        }
        final states = state.states;

        final validCustomerId = customers.any((c) => c.id == _selectedCustomerId)
            ? _selectedCustomerId
            : null;
        final validStateId = states.any((st) => st.id == _selectedStateId)
            ? _selectedStateId
            : null;

        return Scaffold(
          appBar: const CustomAppBar(title: 'Add New Site'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.isFormOptionsLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  if (state.formOptionsError != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.formOptionsError!,
                              style: TextStyles.bodySm.copyWith(
                                color: AppColors.onErrorContainer,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.read<SiteBloc>().add(
                                  const LoadSiteFormOptionsEvent(
                                    forceRefresh: true,
                                  ),
                                ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  CustomTextField(
                    label: 'Site / Plant Name',
                    hint: 'Enter site / plant name',
                    controller: _siteNameController,
                    validator: (val) =>
                        InputValidators.validateRequired(val, 'Site name'),
                  ),
                  const SizedBox(height: 16),
                  CustomDropdownField<String>(
                    label: 'Customer Entity',
                    hint: state.isFormOptionsLoading && customers.isEmpty
                        ? 'Loading customers...'
                        : 'Select customer',
                    isRequired: true,
                    enabled: !_isCustomerLocked,
                    value: validCustomerId,
                    prefixIcon: Icons.business_outlined,
                    items: customers
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c.id,
                            child: Text(
                              c.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    validator: (val) =>
                        (val == null || val.isEmpty) ? 'Customer is required' : null,
                    onChanged: _isCustomerLocked
                        ? null
                        : (val) {
                            if (val == null) return;
                            final match =
                                customers.firstWhere((c) => c.id == val);
                            setState(() {
                              _selectedCustomerId = val;
                              _selectedCustomerName = match.name;
                            });
                          },
                  ),
                  if (!_isCustomerLocked &&
                      !state.isFormOptionsLoading &&
                      customers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          Text(
                            'No customers available yet.',
                            style: TextStyles.bodySm.copyWith(
                              color: AppColors.outline,
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await Navigator.pushNamed(
                                context,
                                AppRoutes.adminAddCustomer,
                              );
                              if (context.mounted) {
                                context.read<SiteBloc>().add(
                                      const LoadSiteFormOptionsEvent(
                                        forceRefresh: true,
                                      ),
                                    );
                              }
                            },
                            child: const Text('Add Customer'),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  CustomDropdownField<String>(
                    label: 'State / Region',
                    hint: state.isFormOptionsLoading && states.isEmpty
                        ? 'Loading states...'
                        : 'Select state',
                    isRequired: true,
                    value: validStateId,
                    prefixIcon: Icons.location_on_outlined,
                    items: states
                        .map(
                          (st) => DropdownMenuItem<String>(
                            value: st.id,
                            child: Text(
                              st.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    validator: (val) =>
                        (val == null || val.isEmpty) ? 'State is required' : null,
                    onChanged: (val) {
                      if (val == null) return;
                      final match = states.firstWhere((st) => st.id == val);
                      setState(() {
                        _selectedStateId = val;
                        _selectedStateName = match.name;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Full Plant Address',
                    hint: 'Enter full factory / site address',
                    controller: _addressController,
                    maxLines: 3,
                    validator: (val) =>
                        InputValidators.validateRequired(val, 'Address'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Site Contact Email',
                    hint: 'Enter site email (optional)',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    isRequired: false,
                    validator: _validateOptionalEmail,
                  ),
                  const SizedBox(height: 16),
                  CountryCodePhoneField(
                    label: 'Mobile Number',
                    hint: 'Enter mobile number (optional)',
                    controller: _phoneController,
                    initialCountryCode: _selectedCountryCode,
                    isRequired: false,
                    onCountryChanged: (code) => _selectedCountryCode = code,
                    validator: _validateOptionalPhone,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Latitude',
                          hint: 'Enter latitude (optional)',
                          controller: _latController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          isRequired: false,
                          validator: (v) =>
                              _validateOptionalNumber(v, 'latitude'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Longitude',
                          hint: 'Enter longitude (optional)',
                          controller: _lngController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          isRequired: false,
                          validator: (v) =>
                              _validateOptionalNumber(v, 'longitude'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Additional Contact Details',
                    hint: 'Enter additional contact notes (optional)',
                    controller: _notesController,
                    maxLines: 2,
                    isRequired: false,
                  ),
                  const SizedBox(height: 16),
                  CustomDropdownField<bool>(
                    label: 'Status',
                    value: _isActive,
                    isRequired: true,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Active')),
                      DropdownMenuItem(value: false, child: Text('Inactive')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _isActive = val);
                    },
                  ),
                  const SizedBox(height: 28),
                  CustomButton(
                    text: 'Save Site',
                    icon: Icons.add_location_alt_outlined,
                    isLoading: isSubmitting,
                    onPressed: _saveSite,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
