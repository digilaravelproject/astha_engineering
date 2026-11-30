import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/officer_dashboard_entity.dart';
import '../../domain/usecases/get_officer_dashboard_usecase.dart';

// EVENTS
abstract class OfficerDashboardEvent extends Equatable {
  const OfficerDashboardEvent();
  @override
  List<Object?> get props => [];
}

class LoadOfficerDashboardEvent extends OfficerDashboardEvent {
  final bool refresh;
  final Completer<void>? completer;

  const LoadOfficerDashboardEvent({this.refresh = false, this.completer});

  @override
  List<Object?> get props => [refresh];
}

// STATES
abstract class OfficerDashboardState extends Equatable {
  const OfficerDashboardState();
  @override
  List<Object?> get props => [];
}

class OfficerDashboardInitialState extends OfficerDashboardState {}

class OfficerDashboardLoadingState extends OfficerDashboardState {}

class OfficerDashboardLoadedState extends OfficerDashboardState {
  final OfficerDashboardDataEntity data;

  const OfficerDashboardLoadedState({required this.data});

  @override
  List<Object?> get props => [data];
}

class OfficerDashboardErrorState extends OfficerDashboardState {
  final String message;
  const OfficerDashboardErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC
class OfficerDashboardBloc
    extends Bloc<OfficerDashboardEvent, OfficerDashboardState> {
  final GetOfficerDashboardUseCase getOfficerDashboardUseCase;

  OfficerDashboardBloc({required this.getOfficerDashboardUseCase})
      : super(OfficerDashboardInitialState()) {
    on<LoadOfficerDashboardEvent>((event, emit) async {
      try {
        if (!event.refresh || state is! OfficerDashboardLoadedState) {
          emit(OfficerDashboardLoadingState());
        }
        final result = await getOfficerDashboardUseCase();
        if (result.data != null) {
          emit(OfficerDashboardLoadedState(data: result.data!));
        } else {
          if (!event.refresh || state is! OfficerDashboardLoadedState) {
            emit(OfficerDashboardErrorState(
              result.error ?? 'Failed to load officer dashboard counts.',
            ));
          }
        }
      } catch (e) {
        if (!event.refresh || state is! OfficerDashboardLoadedState) {
          emit(OfficerDashboardErrorState(e.toString()));
        }
      } finally {
        if (event.completer?.isCompleted == false) {
          event.completer?.complete();
        }
      }
    });
  }
}
