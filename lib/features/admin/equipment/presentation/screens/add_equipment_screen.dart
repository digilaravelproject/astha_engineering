import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/utils/input_validators.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/custom_dropdown_field.dart';
import 'package:astha_engineering/core/widgets/custom_text_field.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/equipment/presentation/bloc/equipment_bloc.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/admin/sites/presentation/bloc/site_bloc.dart';

class AddEquipmentScreen extends StatefulWidget {
  const AddEquipmentScreen({super.key});

  @override
  State<AddEquipmentScreen> createState() => _AddEquipmentScreenState();
}

class _AddEquipmentScreenState extends State<AddEquipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _shortNameController = TextEditingController();
  final _codeController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialController = TextEditingController();
  final _makeController = TextEditingController();
  final _ratedCapacityController = TextEditingController();
  final _swlCapacityController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _status = 'active';
  SiteEntity? _selectedSite;

  @override
  void initState() {
    super.initState();
    context.read<SiteBloc>().add(const LoadSitesEvent());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortNameController.dispose();
    _codeController.dispose();
    _modelController.dispose();
    _serialController.dispose();
    _makeController.dispose();
    _ratedCapacityController.dispose();
    _swlCapacityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveEquipment() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedSite == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a site'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final site = _selectedSite!;
    final specs = <String, String>{
      'Model': _modelController.text.trim(),
      if (_shortNameController.text.trim().isNotEmpty)
        'Short Name': _shortNameController.text.trim(),
      if (_ratedCapacityController.text.trim().isNotEmpty)
        'Rated Capacity': _ratedCapacityController.text.trim(),
      if (_swlCapacityController.text.trim().isNotEmpty)
        'SWL Capacity': _swlCapacityController.text.trim(),
      if (_descriptionController.text.trim().isNotEmpty)
        'Description': _descriptionController.text.trim(),
    };

    final newEquipment = EquipmentEntity(
      id: '',
      name: _nameController.text.trim(),
      equipmentCode: _codeController.text.trim().isNotEmpty
          ? _codeController.text.trim()
          : _modelController.text.trim(),
      serialNumber: _serialController.text.trim(),
      customerId: site.customerId,
      customerName: site.customerName,
      siteId: site.id,
      siteName: site.name,
      category: _shortNameController.text.trim().isNotEmpty
          ? _shortNameController.text.trim()
          : 'General',
      manufacturer: _makeController.text.trim(),
      installationDate: '',
      status: _status,
      condition: 'operational',
      specifications: specs,
    );

    context.read<EquipmentBloc>().add(AddEquipmentSubmitEvent(newEquipment));
  }

  String _formatSiteLabel(SiteEntity site) {
    final addr = site.address.trim();
    if (addr.isNotEmpty) {
      return '${site.name} ($addr)';
    }
    return site.name;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EquipmentBloc, EquipmentState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == EquipmentActionType.add,
      listener: (context, state) {
        if (state.actionStatus == EquipmentActionStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Equipment added!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == EquipmentActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to add equipment'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
      appBar: const CustomAppBar(title: 'Add New Equipment'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Name',
                hint: 'Enter equipment name',
                controller: _nameController,
                validator: (val) => InputValidators.validateRequired(val, 'Name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Model',
                hint: 'Enter equipment model',
                controller: _modelController,
                validator: (val) => InputValidators.validateRequired(val, 'Model'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Serial No',
                hint: 'Enter serial number',
                controller: _serialController,
                validator: (val) => InputValidators.validateRequired(val, 'Serial no'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Make',
                hint: 'Enter make / manufacturer',
                controller: _makeController,
                validator: (val) => InputValidators.validateRequired(val, 'Make'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Short Name',
                hint: 'e.g. RSC',
                controller: _shortNameController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Equipment Code',
                hint: 'e.g. AE-EQ-1042',
                controller: _codeController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Rated Capacity',
                hint: 'e.g. 75 kW / 100 HP',
                controller: _ratedCapacityController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'SWL Capacity',
                hint: 'e.g. 8.5 bar',
                controller: _swlCapacityController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Description',
                hint: 'Enter equipment description',
                controller: _descriptionController,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              CustomDropdownField<String>(
                label: 'Status',
                isRequired: true,
                value: _status,
                prefixIcon: Icons.toggle_on_outlined,
                items: const [
                  DropdownMenuItem(value: 'active', child: Text('Active')),
                  DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _status = val);
                },
              ),
              const SizedBox(height: 16),
              BlocBuilder<SiteBloc, SiteState>(
                builder: (context, state) {
                  final sites = state.sites;
                  final isLoading =
                      state.status == SiteViewStatus.loading && sites.isEmpty;

                  if (_selectedSite == null && sites.isNotEmpty) {
                    _selectedSite = sites.first;
                  } else if (_selectedSite != null &&
                      sites.isNotEmpty &&
                      !sites.any((s) => s.id == _selectedSite!.id)) {
                    _selectedSite = sites.first;
                  }

                  return CustomDropdownField<SiteEntity>(
                    label: 'Site',
                    isRequired: true,
                    hint: isLoading ? 'Loading sites...' : 'Select site',
                    value: _selectedSite != null &&
                            sites.any((s) => s.id == _selectedSite!.id)
                        ? sites.firstWhere((s) => s.id == _selectedSite!.id)
                        : null,
                    prefixIcon: Icons.factory_outlined,
                    items: sites
                        .map(
                          (s) => DropdownMenuItem<SiteEntity>(
                            value: s,
                            child: Text(
                              _formatSiteLabel(s),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: isLoading
                        ? null
                        : (val) {
                            if (val != null) setState(() => _selectedSite = val);
                          },
                  );
                },
              ),
              const SizedBox(height: 28),
              BlocBuilder<EquipmentBloc, EquipmentState>(
                builder: (context, state) {
                  return CustomButton(
                    text: 'Save Equipment Asset',
                    icon: Icons.save_outlined,
                    isLoading: state.isSubmitting &&
                        state.actionType == EquipmentActionType.add,
                    onPressed: state.isSubmitting ? null : _saveEquipment,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
