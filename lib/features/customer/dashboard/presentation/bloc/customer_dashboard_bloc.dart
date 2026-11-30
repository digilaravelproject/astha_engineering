import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/customer_dashboard_entity.dart';
import '../../domain/usecases/get_customer_dashboard_usecase.dart';

// EVENTS
abstract class CustomerDashboardEvent extends Equatable {
  const CustomerDashboardEvent();
  @override
  List<Object?> get props => [];
}

class LoadCustomerDashboardEvent extends CustomerDashboardEvent {
  final bool refresh;
  final Completer<void>? completer;

  const LoadCustomerDashboardEvent({this.refresh = false, this.completer});

  @override
  List<Object?> get props => [refresh];
}

// STATES
abstract class CustomerDashboardState extends Equatable {
  const CustomerDashboardState();
  @override
  List<Object?> get props => [];
}

class CustomerDashboardInitialState extends CustomerDashboardState {}

class CustomerDashboardLoadingState extends CustomerDashboardState {}

class CustomerDashboardLoadedState extends CustomerDashboardState {
  final CustomerDashboardDataEntity data;

  const CustomerDashboardLoadedState({required this.data});

  @override
  List<Object?> get props => [data];
}

class CustomerDashboardErrorState extends CustomerDashboardState {
  final String message;
  const CustomerDashboardErrorState(this.message);
  @override
  List<Object?> get props => [message];
}

// BLOC
class CustomerDashboardBloc
    extends Bloc<CustomerDashboardEvent, CustomerDashboardState> {
  final GetCustomerDashboardUseCase getCustomerDashboardUseCase;

  CustomerDashboardBloc({required this.getCustomerDashboardUseCase})
      : super(CustomerDashboardInitialState()) {
    on<LoadCustomerDashboardEvent>((event, emit) async {
      try {
        if (!event.refresh || state is! CustomerDashboardLoadedState) {
          emit(CustomerDashboardLoadingState());
        }
        final result = await getCustomerDashboardUseCase();
        if (result.data != null) {
          emit(CustomerDashboardLoadedState(data: result.data!));
        } else {
          if (!event.refresh || state is! CustomerDashboardLoadedState) {
            emit(CustomerDashboardErrorState(
                result.error ?? 'Failed to load customer dashboard data'));
          }
        }
      } catch (e) {
        if (!event.refresh || state is! CustomerDashboardLoadedState) {
          emit(CustomerDashboardErrorState(e.toString()));
        }
      } finally {
        if (event.completer?.isCompleted == false) {
          event.completer?.complete();
        }
      }
    });
  }
}
