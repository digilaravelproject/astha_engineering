import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/country_code_phone_field.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/state_entity.dart';
import 'package:astha_engineering/features/admin/sites/presentation/bloc/site_bloc.dart';

class EditSiteScreen extends StatefulWidget {
  final SiteEntity? site;

  const EditSiteScreen({super.key, this.site});

  @override
  State<EditSiteScreen> createState() => _EditSiteScreenState();
}

class _EditSiteScreenState extends State<EditSiteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _siteNameController;
  late final TextEditingController _addressController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late final TextEditingController _notesController;

  String _selectedCountryCode = '+91';
  String? _selectedCustomerId;
  String _selectedCustomerName = '';
  String? _selectedStateId;
  String _selectedStateName = '';
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final s = widget.site;
    _siteNameController = TextEditingController(text: s?.name ?? '');
    _addressController = TextEditingController(text: s?.address ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');
    _phoneController = TextEditingController(text: s?.phone ?? '');
    _latController = TextEditingController(
      text: s?.latitude != null ? s!.latitude.toString() : '',
    );
    _lngController = TextEditingController(
      text: s?.longitude != null ? s!.longitude.toString() : '',
    );
    _notesController = TextEditingController(
      text: s?.additionalContactDetails ?? '',
    );
    _selectedCustomerId =
        (s != null && s.customerId.isNotEmpty) ? s.customerId : null;
    _selectedCustomerName = s?.customerName ?? '';
    _selectedStateId = (s != null && s.stateId.isNotEmpty) ? s.stateId : null;
    _selectedStateName = s?.state ?? '';
    _isActive = s?.isActive ?? true;

    context.read<SiteBloc>().add(const LoadSiteFormOptionsEvent());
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

  void _saveChanges() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final current = widget.site;
    if (current == null) return;

    final phoneRaw = _phoneController.text.trim();
    final formattedPhone = phoneRaw.isEmpty
        ? ''
        : CountryCodePhoneField.formatWithCode(_selectedCountryCode, phoneRaw);

    final updated = current.copyWith(
      name: _siteNameController.text.trim(),
      customerId: _selectedCustomerId ?? current.customerId,
      customerName: _selectedCustomerName.isNotEmpty
          ? _selectedCustomerName
          : current.customerName,
      stateId: _selectedStateId ?? current.stateId,
      state: _selectedStateName.isNotEmpty ? _selectedStateName : current.state,
      address: _addressController.text.trim(),
      email: _emailController.text.trim(),
      phone: formattedPhone,
      additionalContactDetails: _notesController.text.trim(),
      latitude: double.tryParse(_latController.text.trim()),
      longitude: double.tryParse(_lngController.text.trim()),
      status: _isActive ? 'active' : 'inactive',
      isActive: _isActive,
    );

    context.read<SiteBloc>().add(UpdateSiteSubmitEvent(updated));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SiteBloc, SiteState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == SiteActionType.update,
      listener: (context, state) {
        if (state.actionStatus == SiteActionStatus.success) {
          context.read<AdminBloc>().add(LoadAdminDashboardEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.actionMessage ?? 'Site details updated successfully!',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == SiteActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to update site.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading =
            state.isSubmitting && state.actionType == SiteActionType.update;

        final customers = List<CustomerEntity>.from(state.customerOptions);
        if (_selectedCustomerId != null &&
            _selectedCustomerId!.isNotEmpty &&
            !customers.any((c) => c.id == _selectedCustomerId)) {
          customers.insert(
            0,
            CustomerEntity(
              id: _selectedCustomerId!,
              name: _selectedCustomerName.isNotEmpty
                  ? _selectedCustomerName
                  : 'Customer #$_selectedCustomerId',
              contactPerson: '',
              email: '',
              phone: '',
              address: '',
            ),
          );
        }

        final states = List<StateEntity>.from(state.states);
        if (_selectedStateId != null &&
            _selectedStateId!.isNotEmpty &&
            !states.any((st) => st.id == _selectedStateId)) {
          states.insert(
            0,
            StateEntity(
              id: _selectedStateId!,
              name: _selectedStateName.isNotEmpty
                  ? _selectedStateName
                  : 'State #$_selectedStateId',
            ),
          );
        }

        final validCustomerId = customers.any((c) => c.id == _selectedCustomerId)
            ? _selectedCustomerId
            : null;
        final validStateId = states.any((st) => st.id == _selectedStateId)
            ? _selectedStateId
            : null;

        return Scaffold(
          appBar: const CustomAppBar(title: 'Edit Site'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pageMargin),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  if (state.isFormOptionsLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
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
                    hint: 'Select customer',
                    isRequired: true,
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
                    onChanged: (val) {
                      if (val == null) return;
                      final match = customers.firstWhere((c) => c.id == val);
                      setState(() {
                        _selectedCustomerId = val;
                        _selectedCustomerName = match.name;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomDropdownField<String>(
                    label: 'State / Region',
                    hint: 'Select state',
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
                    text: 'Save Changes',
                    icon: Icons.check,
                    isLoading: isLoading,
                    onPressed: _saveChanges,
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
