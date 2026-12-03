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

class EditEquipmentScreen extends StatefulWidget {
  final EquipmentEntity? equipment;

  const EditEquipmentScreen({super.key, this.equipment});

  @override
  State<EditEquipmentScreen> createState() => _EditEquipmentScreenState();
}

class _EditEquipmentScreenState extends State<EditEquipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _shortNameController;
  late final TextEditingController _codeController;
  late final TextEditingController _modelController;
  late final TextEditingController _serialController;
  late final TextEditingController _makeController;
  late final TextEditingController _ratedCapacityController;
  late final TextEditingController _swlCapacityController;
  late final TextEditingController _descriptionController;

  late String _status;
  SiteEntity? _selectedSite;

  @override
  void initState() {
    super.initState();
    final eq = widget.equipment;
    _nameController = TextEditingController(text: eq?.name ?? '');
    _shortNameController =
        TextEditingController(text: eq?.specifications['Short Name'] ?? '');
    _codeController = TextEditingController(text: eq?.equipmentCode ?? '');
    _modelController = TextEditingController(
        text: eq?.specifications['Model'] ?? eq?.equipmentCode ?? '');
    _serialController = TextEditingController(text: eq?.serialNumber ?? '');
    _makeController = TextEditingController(text: eq?.manufacturer ?? '');
    _ratedCapacityController =
        TextEditingController(text: eq?.specifications['Rated Capacity'] ?? '');
    _swlCapacityController =
        TextEditingController(text: eq?.specifications['SWL Capacity'] ?? '');
    _descriptionController =
        TextEditingController(text: eq?.specifications['Description'] ?? '');
    final rawStatus = (eq?.status ?? 'active').toLowerCase();
    _status = rawStatus == 'inactive' ? 'inactive' : 'active';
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

  String _formatSiteLabel(SiteEntity site) {
    final addr = site.address.trim();
    if (addr.isNotEmpty) {
      return '${site.name} ($addr)';
    }
    return site.name;
  }

  void _saveChanges() {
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

    final id = widget.equipment?.id;
    if (id == null || id.isEmpty) return;

    final parsedSiteId = int.tryParse(_selectedSite!.id);
    context.read<EquipmentBloc>().add(
          UpdateEquipmentSubmitEvent(id, {
            'site_id': parsedSiteId ?? _selectedSite!.id,
            'name': _nameController.text.trim(),
            'model': _modelController.text.trim(),
            'serial_number': _serialController.text.trim(),
            'manufacturer': _makeController.text.trim(),
            if (_shortNameController.text.trim().isNotEmpty)
              'short_name': _shortNameController.text.trim(),
            if (_codeController.text.trim().isNotEmpty)
              'equipment_code': _codeController.text.trim(),
            if (_ratedCapacityController.text.trim().isNotEmpty)
              'rated_capacity': _ratedCapacityController.text.trim(),
            if (_swlCapacityController.text.trim().isNotEmpty)
              'swl_capacity': _swlCapacityController.text.trim(),
            if (_descriptionController.text.trim().isNotEmpty)
              'description': _descriptionController.text.trim(),
            'status': _status,
          }),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EquipmentBloc, EquipmentState>(
      listenWhen: (prev, curr) =>
          prev.actionStatus != curr.actionStatus &&
          curr.actionType == EquipmentActionType.update,
      listener: (context, state) {
        if (state.actionStatus == EquipmentActionStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Equipment updated!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (state.actionStatus == EquipmentActionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionMessage ?? 'Failed to update equipment'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
      appBar: const CustomAppBar(title: 'Edit Equipment'),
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
                    final targetSiteId = widget.equipment?.siteId;
                    if (targetSiteId != null &&
                        sites.any((s) => s.id == targetSiteId)) {
                      _selectedSite =
                          sites.firstWhere((s) => s.id == targetSiteId);
                    } else {
                      _selectedSite = sites.first;
                    }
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
                    text: 'Save Equipment Changes',
                    icon: Icons.check,
                    isLoading: state.isSubmitting &&
                        state.actionType == EquipmentActionType.update,
                    onPressed: state.isSubmitting ? null : _saveChanges,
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
