import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/features/admin/equipment/domain/entities/equipment_entity.dart';
import 'package:astha_engineering/features/admin/equipment/domain/usecases/equipment_usecases.dart';

// EVENTS
abstract class EquipmentEvent extends Equatable {
  const EquipmentEvent();

  @override
  List<Object?> get props => [];
}

class LoadEquipmentEvent extends EquipmentEvent {
  final String? conditionStatus;
  final String? siteId;
  final bool refresh;
  final Completer<void>? completer;

  const LoadEquipmentEvent({
    this.conditionStatus,
    this.siteId,
    this.refresh = false,
    this.completer,
  });

  @override
  List<Object?> get props => [conditionStatus, siteId, refresh];
}

class LoadMoreEquipmentEvent extends EquipmentEvent {
  const LoadMoreEquipmentEvent();
}

class LoadEquipmentDetailsEvent extends EquipmentEvent {
  final String id;
  final Completer<void>? completer;

  const LoadEquipmentDetailsEvent(this.id, {this.completer});

  @override
  List<Object?> get props => [id];
}

class AddEquipmentSubmitEvent extends EquipmentEvent {
  final EquipmentEntity equipment;

  const AddEquipmentSubmitEvent(this.equipment);

  @override
  List<Object?> get props => [equipment];
}

class UpdateEquipmentSubmitEvent extends EquipmentEvent {
  final String id;
  final Map<String, dynamic> body;

  const UpdateEquipmentSubmitEvent(this.id, this.body);

  @override
  List<Object?> get props => [id, body];
}

class DeleteEquipmentSubmitEvent extends EquipmentEvent {
  final String id;

  const DeleteEquipmentSubmitEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// STATES
enum EquipmentViewStatus { initial, loading, loaded, loadingMore, error }

enum EquipmentActionStatus { idle, submitting, success, failure }

enum EquipmentActionType { none, add, update, delete }

class EquipmentState extends Equatable {
  final EquipmentViewStatus status;
  final List<EquipmentEntity> equipment;
  final int currentPage;
  final int lastPage;
  final int total;
  final String? conditionFilter;
  final String? siteIdFilter;
  final EquipmentEntity? selectedEquipment;
  final bool isDetailLoading;
  final String? errorMessage;
  final EquipmentActionStatus actionStatus;
  final EquipmentActionType actionType;
  final String? actionMessage;

  const EquipmentState({
    this.status = EquipmentViewStatus.initial,
    this.equipment = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.conditionFilter,
    this.siteIdFilter,
    this.selectedEquipment,
    this.isDetailLoading = false,
    this.errorMessage,
    this.actionStatus = EquipmentActionStatus.idle,
    this.actionType = EquipmentActionType.none,
    this.actionMessage,
  });

  bool get hasMore => currentPage < lastPage;
  bool get isSubmitting => actionStatus == EquipmentActionStatus.submitting;

  EquipmentState copyWith({
    EquipmentViewStatus? status,
    List<EquipmentEntity>? equipment,
    int? currentPage,
    int? lastPage,
    int? total,
    String? Function()? conditionFilter,
    String? Function()? siteIdFilter,
    EquipmentEntity? Function()? selectedEquipment,
    bool? isDetailLoading,
    String? Function()? errorMessage,
    EquipmentActionStatus? actionStatus,
    EquipmentActionType? actionType,
    String? Function()? actionMessage,
  }) {
    return EquipmentState(
      status: status ?? this.status,
      equipment: equipment ?? this.equipment,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      conditionFilter:
          conditionFilter != null ? conditionFilter() : this.conditionFilter,
      siteIdFilter: siteIdFilter != null ? siteIdFilter() : this.siteIdFilter,
      selectedEquipment: selectedEquipment != null
          ? selectedEquipment()
          : this.selectedEquipment,
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      actionMessage:
          actionMessage != null ? actionMessage() : this.actionMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        equipment,
        currentPage,
        lastPage,
        total,
        conditionFilter,
        siteIdFilter,
        selectedEquipment,
        isDetailLoading,
        errorMessage,
        actionStatus,
        actionType,
        actionMessage,
      ];
}

// BLOC
class EquipmentBloc extends Bloc<EquipmentEvent, EquipmentState> {
  final GetEquipmentUseCase getEquipmentUseCase;
  final GetEquipmentByIdUseCase getEquipmentByIdUseCase;
  final AddEquipmentUseCase addEquipmentUseCase;
  final UpdateEquipmentUseCase updateEquipmentUseCase;
  final DeleteEquipmentUseCase deleteEquipmentUseCase;

  EquipmentBloc({
    required this.getEquipmentUseCase,
    required this.getEquipmentByIdUseCase,
    required this.addEquipmentUseCase,
    required this.updateEquipmentUseCase,
    required this.deleteEquipmentUseCase,
  }) : super(const EquipmentState()) {
    on<LoadEquipmentEvent>(_onLoad);
    on<LoadMoreEquipmentEvent>(_onLoadMore);
    on<LoadEquipmentDetailsEvent>(_onLoadDetails);
    on<AddEquipmentSubmitEvent>(_onAdd);
    on<UpdateEquipmentSubmitEvent>(_onUpdate);
    on<DeleteEquipmentSubmitEvent>(_onDelete);
  }

  Future<void> _onLoad(
    LoadEquipmentEvent event,
    Emitter<EquipmentState> emit,
  ) async {
    if (!event.refresh || state.equipment.isEmpty) {
      emit(state.copyWith(
        status: EquipmentViewStatus.loading,
        conditionFilter: () => event.conditionStatus,
        siteIdFilter: () => event.siteId,
        errorMessage: () => null,
      ));
    }
    try {
      final res = await getEquipmentUseCase(
        page: 1,
        conditionStatus: event.conditionStatus,
        siteId: event.siteId,
      );
      if (res.failure != null) {
        emit(state.copyWith(
          status: EquipmentViewStatus.error,
          errorMessage: () => res.failure!.message,
        ));
      } else {
        final filter = event.conditionStatus?.toLowerCase();
        var filtered = (filter != null && filter.isNotEmpty)
            ? res.equipment
                .where((e) => e.condition.toLowerCase() == filter)
                .toList()
            : res.equipment;
        if (event.siteId != null && event.siteId!.isNotEmpty) {
          filtered = filtered.where((e) => e.siteId == event.siteId).toList();
        }
        emit(state.copyWith(
          status: EquipmentViewStatus.loaded,
          equipment: filtered,
          currentPage: res.currentPage,
          lastPage: res.lastPage,
          total: (filter != null && filter.isNotEmpty) ||
                  (event.siteId != null && event.siteId!.isNotEmpty)
              ? filtered.length
              : res.total,
          conditionFilter: () => event.conditionStatus,
          siteIdFilter: () => event.siteId,
          errorMessage: () => null,
        ));
      }
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onLoadMore(
    LoadMoreEquipmentEvent event,
    Emitter<EquipmentState> emit,
  ) async {
    if (!state.hasMore || state.status == EquipmentViewStatus.loadingMore) {
      return;
    }
    emit(state.copyWith(status: EquipmentViewStatus.loadingMore));
    final nextPage = state.currentPage + 1;
    final res = await getEquipmentUseCase(
      page: nextPage,
      conditionStatus: state.conditionFilter,
      siteId: state.siteIdFilter,
    );
    if (res.failure == null) {
      emit(state.copyWith(
        status: EquipmentViewStatus.loaded,
        equipment: [...state.equipment, ...res.equipment],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
      ));
    } else {
      emit(state.copyWith(status: EquipmentViewStatus.loaded));
    }
  }

  Future<void> _onLoadDetails(
    LoadEquipmentDetailsEvent event,
    Emitter<EquipmentState> emit,
  ) async {
    emit(state.copyWith(isDetailLoading: true, errorMessage: () => null));
    try {
      final res = await getEquipmentByIdUseCase(event.id);
      if (res.equipment != null) {
        emit(state.copyWith(
          selectedEquipment: () => res.equipment,
          isDetailLoading: false,
        ));
      } else {
        emit(state.copyWith(
          isDetailLoading: false,
          errorMessage: () => res.failure?.message,
        ));
      }
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onAdd(
    AddEquipmentSubmitEvent event,
    Emitter<EquipmentState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: EquipmentActionStatus.submitting,
      actionType: EquipmentActionType.add,
      actionMessage: () => null,
    ));
    final res = await addEquipmentUseCase(event.equipment);
    if (res.success) {
      final updated = res.equipment != null
          ? [res.equipment!, ...state.equipment]
          : state.equipment;
      emit(state.copyWith(
        equipment: updated,
        total: state.total + 1,
        actionStatus: EquipmentActionStatus.success,
        actionType: EquipmentActionType.add,
        actionMessage: () => 'Equipment added successfully!',
      ));
    } else {
      emit(state.copyWith(
        actionStatus: EquipmentActionStatus.failure,
        actionType: EquipmentActionType.add,
        actionMessage: () => res.failure?.message ?? 'Failed to add equipment',
      ));
    }
  }

  Future<void> _onUpdate(
    UpdateEquipmentSubmitEvent event,
    Emitter<EquipmentState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: EquipmentActionStatus.submitting,
      actionType: EquipmentActionType.update,
      actionMessage: () => null,
    ));
    final res = await updateEquipmentUseCase(event.id, event.body);
    if (res.success && res.equipment != null) {
      final updatedList = state.equipment
          .map((e) => e.id == event.id ? res.equipment! : e)
          .toList();
      emit(state.copyWith(
        equipment: updatedList,
        selectedEquipment: () => res.equipment,
        actionStatus: EquipmentActionStatus.success,
        actionType: EquipmentActionType.update,
        actionMessage: () => 'Equipment updated successfully!',
      ));
    } else {
      emit(state.copyWith(
        actionStatus: EquipmentActionStatus.failure,
        actionType: EquipmentActionType.update,
        actionMessage: () =>
            res.failure?.message ?? 'Failed to update equipment',
      ));
    }
  }

  Future<void> _onDelete(
    DeleteEquipmentSubmitEvent event,
    Emitter<EquipmentState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: EquipmentActionStatus.submitting,
      actionType: EquipmentActionType.delete,
      actionMessage: () => null,
    ));
    final res = await deleteEquipmentUseCase(event.id);
    if (res.success) {
      final updatedList =
          state.equipment.where((e) => e.id != event.id).toList();
      emit(state.copyWith(
        equipment: updatedList,
        total: state.total > 0 ? state.total - 1 : 0,
        actionStatus: EquipmentActionStatus.success,
        actionType: EquipmentActionType.delete,
        actionMessage: () => 'Equipment deleted successfully!',
      ));
    } else {
      emit(state.copyWith(
        actionStatus: EquipmentActionStatus.failure,
        actionType: EquipmentActionType.delete,
        actionMessage: () =>
            res.failure?.message ?? 'Failed to delete equipment',
      ));
    }
  }
}
