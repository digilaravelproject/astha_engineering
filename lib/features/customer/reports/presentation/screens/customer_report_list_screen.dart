import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/core/di/injection_container.dart';
import 'package:astha_engineering/features/inspection_officer/assigned_inspections/presentation/bloc/assigned_inspections_bloc.dart';
import 'package:astha_engineering/features/inspection_officer/history/presentation/screens/officer_inspection_history_screen.dart';

class CustomerReportListScreen extends StatelessWidget {
  final bool isEmbedded;
  final String? equipmentId;

  const CustomerReportListScreen({
    super.key,
    this.isEmbedded = false,
    this.equipmentId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AssignedInspectionsBloc>(
      create: (_) => sl<AssignedInspectionsBloc>(),
      child: OfficerInspectionHistoryScreen(
        isEmbedded: isEmbedded,
        equipmentId: equipmentId,
      ),
    );
  }
}
