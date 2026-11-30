import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:astha_engineering/core/constants/app_colors.dart';
import 'package:astha_engineering/core/constants/app_sizes.dart';
import 'package:astha_engineering/core/theme/text_styles.dart';
import 'package:astha_engineering/core/utils/id_formatter.dart';
import 'package:astha_engineering/core/widgets/custom_app_bar.dart';
import 'package:astha_engineering/core/widgets/custom_button.dart';
import 'package:astha_engineering/core/widgets/error_view_widget.dart';
import 'package:astha_engineering/core/widgets/skeleton_loader.dart';
import 'package:astha_engineering/core/widgets/status_badge.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import 'package:astha_engineering/features/customer/sites/presentation/bloc/customer_sites_bloc.dart';
import 'package:astha_engineering/routes/app_routes.dart';

class CustomerSiteDetailsScreen extends StatefulWidget {
  final SiteEntity? site;

  const CustomerSiteDetailsScreen({super.key, this.site});

  @override
  State<CustomerSiteDetailsScreen> createState() =>
      _CustomerSiteDetailsScreenState();
}

class _CustomerSiteDetailsScreenState extends State<CustomerSiteDetailsScreen> {
  SiteEntity? _initialSite;
  bool _requestedDetails = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requestedDetails) {
      final routeSite =
          ModalRoute.of(context)?.settings.arguments as SiteEntity?;
      _initialSite = widget.site ?? routeSite;
      final id = _initialSite?.id;
      if (id != null && id.isNotEmpty) {
        _requestedDetails = true;
        context.read<CustomerSitesBloc>().add(LoadMySiteDetailsEvent(id));
      }
    }
  }

  SiteEntity? _resolveSite(CustomerSitesState state) {
    final targetId = _initialSite?.id ?? widget.site?.id;
    if (state is CustomerSitesLoadedState) {
      if (targetId == null || targetId.isEmpty) {
        return state.selectedSite ?? _initialSite ?? widget.site;
      }
      if (state.selectedSite?.id == targetId) {
        return state.selectedSite;
      }
      for (final item in state.sites) {
        if (item.id == targetId) return item;
      }
    } else if (state is CustomerSiteDetailsLoadedState) {
      if (targetId == null ||
          targetId.isEmpty ||
          state.site.id == targetId) {
        return state.site;
      }
    }
    return _initialSite ?? widget.site;
  }

  Future<void> _onRefresh() async {
    final id = _initialSite?.id ?? widget.site?.id;
    if (id == null || id.isEmpty) return;
    final completer = Completer<void>();
    context.read<CustomerSitesBloc>().add(
          LoadMySiteDetailsEvent(id, completer: completer),
        );
    await completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerSitesBloc, CustomerSitesState>(
      builder: (context, state) {
        final s = _resolveSite(state);
        final isDetailLoading = state is CustomerSitesLoadedState
            ? state.isDetailLoading
            : state is CustomerSitesLoadingState;

        return Scaffold(
          backgroundColor: AppColors.surfaceContainerLow,
          appBar: CustomAppBar(
            title: 'Site Details',
            subtitle: s?.name.isNotEmpty == true ? s!.name : null,
          ),
          body: _buildBody(context, state, s, isDetailLoading),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    CustomerSitesState state,
    SiteEntity? s,
    bool isDetailLoading,
  ) {
    if (s == null && isDetailLoading) {
      return const SkeletonDetailLoader();
    }

    if (s == null) {
      final errorMsg = state is CustomerSitesErrorState
          ? state.message
          : (state is CustomerSitesLoadedState
              ? state.detailErrorMessage
              : null);
      return ErrorViewWidget(
        message: errorMsg ?? 'Site details unavailable.',
        onRetry: (_initialSite?.id ?? widget.site?.id) != null
            ? () {
                final id = (_initialSite?.id ?? widget.site?.id)!;
                context
                    .read<CustomerSitesBloc>()
                    .add(LoadMySiteDetailsEvent(id));
              }
            : null,
      );
    }

    final fullLoc = [s.address, s.state]
        .where((e) => e.trim().isNotEmpty)
        .join(', ');

    final coordsText = (s.latitude != null && s.longitude != null)
        ? '${s.latitude!.toStringAsFixed(4)}° N, ${s.longitude!.toStringAsFixed(4)}° E'
        : 'Not specified';

    final effectiveEmail = s.email.isNotEmpty
        ? s.email
        : (s.customer?.email.isNotEmpty == true ? s.customer!.email : '');
    final effectivePhone = s.phone.isNotEmpty
        ? s.phone
        : (s.customer?.phone.isNotEmpty == true ? s.customer!.phone : '');

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDetailLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08124A91),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.name.isNotEmpty ? s.name : 'Plant Details',
                          style: TextStyles.headlineSm,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: s.statusLabel,
                        type:
                            s.isActive ? BadgeType.success : BadgeType.neutral,
                      ),
                    ],
                  ),
                  if (fullLoc.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: AppColors.outline,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            fullLoc,
                            style: TextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08124A91),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Plant & Contact Details', style: TextStyles.titleMd),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Site ID',
                    IdFormatter.formatSiteId(s.id).isNotEmpty
                        ? IdFormatter.formatSiteId(s.id)
                        : 'Not specified',
                    isMono: IdFormatter.formatSiteId(s.id).isNotEmpty,
                  ),
                  _buildDetailRow(
                    'State / Region',
                    s.state.isNotEmpty ? s.state : 'Not specified',
                  ),
                  _buildDetailRow(
                    'Email',
                    effectiveEmail.isNotEmpty ? effectiveEmail : 'Not specified',
                  ),
                  _buildDetailRow(
                    'Mobile Number',
                    effectivePhone.isNotEmpty ? effectivePhone : 'Not specified',
                  ),
                  _buildDetailRow(
                    'Additional Notes',
                    s.additionalContactDetails.isNotEmpty
                        ? s.additionalContactDetails
                        : 'Not specified',
                  ),
                  _buildDetailRow(
                    'GPS Coordinates',
                    coordsText,
                    isMono: s.latitude != null && s.longitude != null,
                  ),
                  _buildDetailRow(
                    'Installed Assets',
                    '${s.totalEquipment} Units',
                  ),
                  _buildDetailRow('Status', s.statusLabel),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildCustomerDetailsCard(s),
            const SizedBox(height: 24),
            CustomButton(
              text: 'View Installed Equipment',
              icon: Icons.precision_manufacturing,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.customerEquipment,
                arguments: s,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerDetailsCard(SiteEntity s) {
    final c = s.customer;
    final formattedCustomerId = IdFormatter.formatCustomerId(s.customerId);
    final contactPerson =
        (c?.contactPerson.isNotEmpty ?? false) ? c!.contactPerson : 'Not specified';
    final email = (c?.email.isNotEmpty ?? false) ? c!.email : 'Not specified';
    final phone = (c?.phone.isNotEmpty ?? false) ? c!.phone : 'Not specified';
    final address =
        (c?.address.isNotEmpty ?? false) ? c!.address : 'Not specified';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08124A91),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Customer Details', style: TextStyles.titleMd),
          const SizedBox(height: 12),
          _buildDetailRow(
            'Customer ID',
            formattedCustomerId.isNotEmpty
                ? formattedCustomerId
                : 'Not specified',
            isMono: formattedCustomerId.isNotEmpty,
          ),
          _buildDetailRow(
            'Company Name',
            s.customerName.isNotEmpty ? s.customerName : 'Not specified',
          ),
          _buildDetailRow('Contact Person', contactPerson),
          _buildDetailRow('Email', email),
          _buildDetailRow('Phone', phone),
          _buildDetailRow('Billing Address', address),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyles.bodySm.copyWith(color: AppColors.outline),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: isMono
                  ? TextStyles.monoSm
                  : TextStyles.bodyMd.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
