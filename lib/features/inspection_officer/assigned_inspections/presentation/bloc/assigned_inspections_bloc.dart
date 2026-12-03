import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/features/admin/inspections/domain/entities/inspection_entity.dart';
import '../../domain/usecases/get_assigned_inspections_usecase.dart';

// EVENTS
abstract class AssignedInspectionsEvent extends Equatable {
  const AssignedInspectionsEvent();
  @override
  List<Object?> get props => [];
}

class LoadAssignedInspectionsEvent extends AssignedInspectionsEvent {
  final String? statusFilter;
  final bool today;
  final bool refresh;
  final Completer<void>? completer;

  const LoadAssignedInspectionsEvent({
    this.statusFilter,
    this.today = false,
    this.refresh = false,
    this.completer,
  });

  @override
  List<Object?> get props => [statusFilter, today, refresh];
}

class LoadMoreAssignedInspectionsEvent extends AssignedInspectionsEvent {
  const LoadMoreAssignedInspectionsEvent();
}

class SearchAssignedInspectionsEvent extends AssignedInspectionsEvent {
  final String query;
  const SearchAssignedInspectionsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadAssignedSiteDetailsEvent extends AssignedInspectionsEvent {
  final String id;
  const LoadAssignedSiteDetailsEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class CompleteInspectionSubmitEvent extends AssignedInspectionsEvent {
  final String id;
  final Map<String, dynamic> payload;

  const CompleteInspectionSubmitEvent(this.id, this.payload);

  @override
  List<Object?> get props => [id, payload];
}

class LoadOfficerHistoryEvent extends AssignedInspectionsEvent {
  final bool refresh;
  final String? equipmentId;
  final Completer<void>? completer;

  const LoadOfficerHistoryEvent({
    this.refresh = false,
    this.equipmentId,
    this.completer,
  });

  @override
  List<Object?> get props => [refresh, equipmentId];
}

class LoadMoreOfficerHistoryEvent extends AssignedInspectionsEvent {
  const LoadMoreOfficerHistoryEvent();
}

// STATES
enum AssignedInspectionsViewStatus { initial, loading, loaded, loadingMore, error }

class AssignedInspectionsState extends Equatable {
  final AssignedInspectionsViewStatus status;
  final List<InspectionEntity> inspections;
  final int currentPage;
  final int lastPage;
  final int total;
  final String? statusFilter;
  final String searchQuery;
  final String? errorMessage;
  final InspectionEntity? selectedInspection;
  final bool isDetailLoading;
  final bool isSubmitting;
  final bool submitSuccess;
  final String? submitError;
  final AssignedInspectionsViewStatus historyStatus;
  final List<InspectionEntity> historyItems;
  final int historyPage;
  final int historyLastPage;
  final int historyTotal;
  final String? historyError;

  const AssignedInspectionsState({
    this.status = AssignedInspectionsViewStatus.initial,
    this.inspections = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.statusFilter,
    this.searchQuery = '',
    this.errorMessage,
    this.selectedInspection,
    this.isDetailLoading = false,
    this.isSubmitting = false,
    this.submitSuccess = false,
    this.submitError,
    this.historyStatus = AssignedInspectionsViewStatus.initial,
    this.historyItems = const [],
    this.historyPage = 1,
    this.historyLastPage = 1,
    this.historyTotal = 0,
    this.historyError,
  });

  bool get hasMore => currentPage < lastPage;
  bool get hasMoreHistory => historyPage < historyLastPage;

  List<InspectionEntity> get filteredInspections {
    if (searchQuery.isEmpty) return inspections;
    final q = searchQuery.toLowerCase();
    return inspections.where((item) {
      return item.inspectionCode.toLowerCase().contains(q) ||
          item.equipmentName.toLowerCase().contains(q) ||
          item.siteName.toLowerCase().contains(q) ||
          item.customerName.toLowerCase().contains(q);
    }).toList();
  }

  AssignedInspectionsState copyWith({
    AssignedInspectionsViewStatus? status,
    List<InspectionEntity>? inspections,
    int? currentPage,
    int? lastPage,
    int? total,
    String? Function()? statusFilter,
    String? searchQuery,
    String? Function()? errorMessage,
    InspectionEntity? Function()? selectedInspection,
    bool? isDetailLoading,
    bool? isSubmitting,
    bool? submitSuccess,
    String? Function()? submitError,
    AssignedInspectionsViewStatus? historyStatus,
    List<InspectionEntity>? historyItems,
    int? historyPage,
    int? historyLastPage,
    int? historyTotal,
    String? Function()? historyError,
  }) {
    return AssignedInspectionsState(
      status: status ?? this.status,
      inspections: inspections ?? this.inspections,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      statusFilter: statusFilter != null ? statusFilter() : this.statusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      selectedInspection: selectedInspection != null
          ? selectedInspection()
          : this.selectedInspection,
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitSuccess: submitSuccess ?? this.submitSuccess,
      submitError: submitError != null ? submitError() : this.submitError,
      historyStatus: historyStatus ?? this.historyStatus,
      historyItems: historyItems ?? this.historyItems,
      historyPage: historyPage ?? this.historyPage,
      historyLastPage: historyLastPage ?? this.historyLastPage,
      historyTotal: historyTotal ?? this.historyTotal,
      historyError: historyError != null ? historyError() : this.historyError,
    );
  }

  @override
  List<Object?> get props => [
        status,
        inspections,
        currentPage,
        lastPage,
        total,
        statusFilter,
        searchQuery,
        errorMessage,
        selectedInspection,
        isDetailLoading,
        isSubmitting,
        submitSuccess,
        submitError,
        historyStatus,
        historyItems,
        historyPage,
        historyLastPage,
        historyTotal,
        historyError,
      ];
}

// BLOC
class AssignedInspectionsBloc
    extends Bloc<AssignedInspectionsEvent, AssignedInspectionsState> {
  final GetAssignedInspectionsUseCase getAssignedInspectionsUseCase;
  final GetAssignedSiteDetailsUseCase getAssignedSiteDetailsUseCase;
  final CompleteInspectionUseCase completeInspectionUseCase;
  final GetOfficerHistoryUseCase getOfficerHistoryUseCase;

  AssignedInspectionsBloc({
    required this.getAssignedInspectionsUseCase,
    required this.getAssignedSiteDetailsUseCase,
    required this.completeInspectionUseCase,
    required this.getOfficerHistoryUseCase,
  }) : super(const AssignedInspectionsState()) {
    on<LoadAssignedInspectionsEvent>(_onLoad);
    on<LoadMoreAssignedInspectionsEvent>(_onLoadMore);
    on<SearchAssignedInspectionsEvent>(_onSearch);
    on<LoadAssignedSiteDetailsEvent>(_onLoadDetails);
    on<CompleteInspectionSubmitEvent>(_onComplete);
    on<LoadOfficerHistoryEvent>(_onLoadHistory);
    on<LoadMoreOfficerHistoryEvent>(_onLoadMoreHistory);
  }

  Future<void> _onLoad(
    LoadAssignedInspectionsEvent event,
    Emitter<AssignedInspectionsState> emit,
  ) async {
    if (!event.refresh || state.inspections.isEmpty) {
      emit(state.copyWith(
        status: AssignedInspectionsViewStatus.loading,
        statusFilter: () => event.statusFilter,
        errorMessage: () => null,
      ));
    }
    try {
      final res = await getAssignedInspectionsUseCase(
        page: 1,
        status: event.statusFilter,
        today: event.today,
      );
      if (res.failure != null) {
        emit(state.copyWith(
          status: AssignedInspectionsViewStatus.error,
          errorMessage: () => res.failure!.message,
        ));
      } else {
        emit(state.copyWith(
          status: AssignedInspectionsViewStatus.loaded,
          inspections: res.inspections,
          currentPage: res.currentPage,
          lastPage: res.lastPage,
          total: res.total,
          statusFilter: () => event.statusFilter,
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
    LoadMoreAssignedInspectionsEvent event,
    Emitter<AssignedInspectionsState> emit,
  ) async {
    if (!state.hasMore ||
        state.status == AssignedInspectionsViewStatus.loadingMore) {
      return;
    }
    emit(state.copyWith(status: AssignedInspectionsViewStatus.loadingMore));
    final nextPage = state.currentPage + 1;
    final res = await getAssignedInspectionsUseCase(
      page: nextPage,
      status: state.statusFilter,
    );
    if (res.failure == null) {
      emit(state.copyWith(
        status: AssignedInspectionsViewStatus.loaded,
        inspections: [...state.inspections, ...res.inspections],
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
      ));
    } else {
      emit(state.copyWith(status: AssignedInspectionsViewStatus.loaded));
    }
  }

  void _onSearch(
    SearchAssignedInspectionsEvent event,
    Emitter<AssignedInspectionsState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query.trim()));
  }

  Future<void> _onLoadDetails(
    LoadAssignedSiteDetailsEvent event,
    Emitter<AssignedInspectionsState> emit,
  ) async {
    emit(state.copyWith(isDetailLoading: true));
    final res = await getAssignedSiteDetailsUseCase(event.id);
    if (res.inspection != null) {
      emit(state.copyWith(
        selectedInspection: () => res.inspection,
        isDetailLoading: false,
      ));
    } else {
      emit(state.copyWith(isDetailLoading: false));
    }
  }

  Future<void> _onComplete(
    CompleteInspectionSubmitEvent event,
    Emitter<AssignedInspectionsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      submitSuccess: false,
      submitError: () => null,
    ));
    final res = await completeInspectionUseCase(event.id, event.payload);
    if (res.success) {
      emit(state.copyWith(
        isSubmitting: false,
        submitSuccess: true,
        submitError: () => null,
      ));
    } else {
      emit(state.copyWith(
        isSubmitting: false,
        submitSuccess: false,
        submitError: () =>
            res.failure?.message ?? 'Failed to submit inspection',
      ));
    }
  }

  Future<void> _onLoadHistory(
    LoadOfficerHistoryEvent event,
    Emitter<AssignedInspectionsState> emit,
  ) async {
    if (!event.refresh || state.historyItems.isEmpty) {
      emit(state.copyWith(
        historyStatus: AssignedInspectionsViewStatus.loading,
        historyError: () => null,
      ));
    }
    try {
      final res = await getOfficerHistoryUseCase(
        page: 1,
        equipmentId: event.equipmentId,
      );
      if (res.failure != null) {
        emit(state.copyWith(
          historyStatus: AssignedInspectionsViewStatus.error,
          historyError: () => res.failure!.message,
        ));
      } else {
        emit(state.copyWith(
          historyStatus: AssignedInspectionsViewStatus.loaded,
          historyItems: res.inspections,
          historyPage: res.currentPage,
          historyLastPage: res.lastPage,
          historyTotal: res.total,
          historyError: () => null,
        ));
      }
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onLoadMoreHistory(
    LoadMoreOfficerHistoryEvent event,
    Emitter<AssignedInspectionsState> emit,
  ) async {
    if (!state.hasMoreHistory ||
        state.historyStatus == AssignedInspectionsViewStatus.loadingMore) {
      return;
    }
    emit(state.copyWith(
      historyStatus: AssignedInspectionsViewStatus.loadingMore,
    ));
    final nextPage = state.historyPage + 1;
    final res = await getOfficerHistoryUseCase(page: nextPage);
    if (res.failure == null) {
      emit(state.copyWith(
        historyStatus: AssignedInspectionsViewStatus.loaded,
        historyItems: [...state.historyItems, ...res.inspections],
        historyPage: res.currentPage,
        historyLastPage: res.lastPage,
        historyTotal: res.total,
      ));
    } else {
      emit(state.copyWith(
        historyStatus: AssignedInspectionsViewStatus.loaded,
      ));
    }
  }
}
