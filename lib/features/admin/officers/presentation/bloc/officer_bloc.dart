import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/shared/models/user_role.dart';

import '../../domain/entities/officer_entity.dart';
import '../../domain/usecases/officer_usecases.dart';

// ==================== EVENTS ====================

abstract class OfficerEvent extends Equatable {
  const OfficerEvent();

  @override
  List<Object?> get props => [];
}

class LoadOfficersEvent extends OfficerEvent {
  final String? statusFilter;
  final bool refresh;
  final Completer<void>? completer;

  const LoadOfficersEvent({
    this.statusFilter,
    this.refresh = false,
    this.completer,
  });

  @override
  List<Object?> get props => [statusFilter, refresh];
}

class LoadMoreOfficersEvent extends OfficerEvent {
  const LoadMoreOfficersEvent();
}

class SearchOfficersEvent extends OfficerEvent {
  final String query;

  const SearchOfficersEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterOfficersByStatusEvent extends OfficerEvent {
  final String? status; // null / '' for All, 'active', 'inactive'

  const FilterOfficersByStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}

class LoadOfficerDetailsEvent extends OfficerEvent {
  final String id;
  final Completer<void>? completer;

  const LoadOfficerDetailsEvent(this.id, {this.completer});

  @override
  List<Object?> get props => [id];
}

class CreateOfficerSubmitEvent extends OfficerEvent {
  final OfficerEntity officer;
  final File? profileImage;

  const CreateOfficerSubmitEvent({required this.officer, this.profileImage});

  @override
  List<Object?> get props => [officer, profileImage?.path];
}

class UpdateOfficerSubmitEvent extends OfficerEvent {
  final OfficerEntity officer;
  final File? profileImage;

  const UpdateOfficerSubmitEvent({required this.officer, this.profileImage});

  @override
  List<Object?> get props => [officer, profileImage?.path];
}

class UpdateOfficerImageSubmitEvent extends OfficerEvent {
  final String id;
  final File profileImage;

  const UpdateOfficerImageSubmitEvent({
    required this.id,
    required this.profileImage,
  });

  @override
  List<Object?> get props => [id, profileImage.path];
}

class DeleteOfficerSubmitEvent extends OfficerEvent {
  final String id;

  const DeleteOfficerSubmitEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// ==================== STATE ====================

enum OfficerViewStatus {
  initial,
  loading,
  loadingMore,
  loaded,
  error,
}

enum OfficerActionStatus {
  idle,
  submitting,
  success,
  failure,
}

enum OfficerActionType {
  none,
  create,
  update,
  updateImage,
  delete,
}

class OfficerState extends Equatable {
  final OfficerViewStatus status;
  final OfficerActionStatus actionStatus;
  final OfficerActionType actionType;
  final List<OfficerEntity> officers;
  final OfficerEntity? selectedOfficer;
  final bool isDetailLoading;
  final String searchQuery;
  final String? statusFilter;
  final int currentPage;
  final int lastPage;
  final int total;
  final String? errorMessage;
  final String? actionMessage;

  const OfficerState({
    this.status = OfficerViewStatus.initial,
    this.actionStatus = OfficerActionStatus.idle,
    this.actionType = OfficerActionType.none,
    this.officers = const [],
    this.selectedOfficer,
    this.isDetailLoading = false,
    this.searchQuery = '',
    this.statusFilter,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.errorMessage,
    this.actionMessage,
  });

  bool get hasMore => currentPage < lastPage;
  bool get isSubmitting => actionStatus == OfficerActionStatus.submitting;

  OfficerState copyWith({
    OfficerViewStatus? status,
    OfficerActionStatus? actionStatus,
    OfficerActionType? actionType,
    List<OfficerEntity>? officers,
    OfficerEntity? selectedOfficer,
    bool clearSelectedOfficer = false,
    bool? isDetailLoading,
    String? searchQuery,
    String? statusFilter,
    bool clearStatusFilter = false,
    int? currentPage,
    int? lastPage,
    int? total,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return OfficerState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      officers: officers ?? this.officers,
      selectedOfficer:
          clearSelectedOfficer ? null : (selectedOfficer ?? this.selectedOfficer),
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      actionMessage:
          clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        actionStatus,
        actionType,
        officers,
        selectedOfficer,
        isDetailLoading,
        searchQuery,
        statusFilter,
        currentPage,
        lastPage,
        total,
        errorMessage,
        actionMessage,
      ];
}

// ==================== BLOC ====================

class OfficerBloc extends Bloc<OfficerEvent, OfficerState> {
  final GetOfficersUseCase getOfficersUseCase;
  final SearchOfficersUseCase searchOfficersUseCase;
  final GetOfficerByIdUseCase getOfficerByIdUseCase;
  final AddOfficerUseCase addOfficerUseCase;
  final UpdateOfficerUseCase updateOfficerUseCase;
  final UpdateOfficerImageUseCase updateOfficerImageUseCase;
  final DeleteOfficerUseCase deleteOfficerUseCase;

  static const int _perPage = 15;

  OfficerBloc({
    required this.getOfficersUseCase,
    required this.searchOfficersUseCase,
    required this.getOfficerByIdUseCase,
    required this.addOfficerUseCase,
    required this.updateOfficerUseCase,
    required this.updateOfficerImageUseCase,
    required this.deleteOfficerUseCase,
  }) : super(const OfficerState()) {
    on<LoadOfficersEvent>(_onLoadOfficers);
    on<LoadMoreOfficersEvent>(_onLoadMoreOfficers);
    on<SearchOfficersEvent>(_onSearchOfficers);
    on<FilterOfficersByStatusEvent>(_onFilterByStatus);
    on<LoadOfficerDetailsEvent>(_onLoadOfficerDetails);
    on<CreateOfficerSubmitEvent>(_onCreateOfficer);
    on<UpdateOfficerSubmitEvent>(_onUpdateOfficer);
    on<UpdateOfficerImageSubmitEvent>(_onUpdateOfficerImage);
    on<DeleteOfficerSubmitEvent>(_onDeleteOfficer);
  }

  Future<void> _onLoadOfficers(
    LoadOfficersEvent event,
    Emitter<OfficerState> emit,
  ) async {
    try {
      final effectiveStatus = event.statusFilter ?? state.statusFilter;
      await _fetchPage(
        emit,
        page: 1,
        query: state.searchQuery,
        statusFilter: effectiveStatus,
        isRefresh: event.refresh,
      );
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onSearchOfficers(
    SearchOfficersEvent event,
    Emitter<OfficerState> emit,
  ) async {
    await _fetchPage(
      emit,
      page: 1,
      query: event.query.trim(),
      statusFilter: state.statusFilter,
    );
  }

  Future<void> _onFilterByStatus(
    FilterOfficersByStatusEvent event,
    Emitter<OfficerState> emit,
  ) async {
    final normalized = (event.status == null || event.status!.isEmpty)
        ? null
        : event.status;
    await _fetchPage(
      emit,
      page: 1,
      query: state.searchQuery,
      statusFilter: normalized,
      forceClearStatusFilter: normalized == null,
    );
  }

  Future<void> _onLoadMoreOfficers(
    LoadMoreOfficersEvent event,
    Emitter<OfficerState> emit,
  ) async {
    if (!state.hasMore ||
        state.status == OfficerViewStatus.loading ||
        state.status == OfficerViewStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(
      status: OfficerViewStatus.loadingMore,
      actionStatus: OfficerActionStatus.idle,
      clearErrorMessage: true,
    ));

    final nextPage = state.currentPage + 1;
    final result = await _executeFetch(
      query: state.searchQuery,
      statusFilter: state.statusFilter,
      page: nextPage,
    );

    if (result.failure != null) {
      emit(state.copyWith(
        status: OfficerViewStatus.loaded,
        actionStatus: OfficerActionStatus.failure,
        actionType: OfficerActionType.none,
        actionMessage: result.failure!.message,
      ));
      return;
    }

    final merged = List<OfficerEntity>.from(state.officers);
    for (final item in result.officers) {
      final idx = merged.indexWhere((e) => e.id == item.id);
      if (idx == -1) {
        merged.add(item);
      } else {
        merged[idx] = item;
      }
    }

    emit(state.copyWith(
      status: OfficerViewStatus.loaded,
      officers: merged,
      currentPage: result.currentPage,
      lastPage: result.lastPage,
      total: result.total,
    ));
  }

  Future<void> _fetchPage(
    Emitter<OfficerState> emit, {
    required int page,
    required String query,
    String? statusFilter,
    bool forceClearStatusFilter = false,
    bool isRefresh = false,
  }) async {
    emit(state.copyWith(
      status: (isRefresh && state.officers.isNotEmpty)
          ? state.status
          : OfficerViewStatus.loading,
      actionStatus: OfficerActionStatus.idle,
      searchQuery: query,
      statusFilter: statusFilter,
      clearStatusFilter: forceClearStatusFilter,
      clearErrorMessage: true,
      clearActionMessage: true,
    ));

    final result = await _executeFetch(
      query: query,
      statusFilter: statusFilter,
      page: page,
    );

    if (result.failure != null) {
      emit(state.copyWith(
        status: OfficerViewStatus.error,
        errorMessage: result.failure!.message,
      ));
      return;
    }

    emit(state.copyWith(
      status: OfficerViewStatus.loaded,
      officers: result.officers,
      currentPage: result.currentPage,
      lastPage: result.lastPage,
      total: result.total,
      clearErrorMessage: true,
    ));
  }

  Future<({List<OfficerEntity> officers, int currentPage, int lastPage, int total, dynamic failure})>
      _executeFetch({
    required String query,
    String? statusFilter,
    required int page,
  }) {
    final roleCode = UserRole.inspectionOfficer.staffRoleCode;
    if (query.isNotEmpty) {
      return searchOfficersUseCase(
        query: query,
        role: roleCode,
        status: statusFilter,
        page: page,
        perPage: _perPage,
      );
    }
    return getOfficersUseCase(
      role: roleCode,
      status: statusFilter,
      page: page,
      perPage: _perPage,
    );
  }

  Future<void> _onLoadOfficerDetails(
    LoadOfficerDetailsEvent event,
    Emitter<OfficerState> emit,
  ) async {
    try {
      emit(state.copyWith(
        isDetailLoading: true,
        actionStatus: OfficerActionStatus.idle,
        clearErrorMessage: true,
      ));

      final res = await getOfficerByIdUseCase(event.id);
      if (res.failure != null || res.officer == null) {
        emit(state.copyWith(
          isDetailLoading: false,
          errorMessage: res.failure?.message ?? 'Failed to load officer details.',
        ));
        return;
      }

      final updatedList = _upsertInList(state.officers, res.officer!);
      emit(state.copyWith(
        isDetailLoading: false,
        selectedOfficer: res.officer,
        officers: updatedList,
        clearErrorMessage: true,
      ));
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onCreateOfficer(
    CreateOfficerSubmitEvent event,
    Emitter<OfficerState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: OfficerActionStatus.submitting,
      actionType: OfficerActionType.create,
      clearActionMessage: true,
    ));

    final res = await addOfficerUseCase(
      event.officer,
      profileImage: event.profileImage,
    );

    if (res.failure != null || res.officer == null) {
      emit(state.copyWith(
        actionStatus: OfficerActionStatus.failure,
        actionType: OfficerActionType.create,
        actionMessage: res.failure?.message ?? 'Failed to add officer.',
      ));
      return;
    }

    final created = res.officer!;
    final updatedList = _matchesFilter(created)
        ? [created, ...state.officers.where((e) => e.id != created.id)]
        : state.officers;

    emit(state.copyWith(
      status: OfficerViewStatus.loaded,
      actionStatus: OfficerActionStatus.success,
      actionType: OfficerActionType.create,
      officers: updatedList,
      selectedOfficer: created,
      total: state.total + 1,
      actionMessage: res.message ?? 'Inspection officer added successfully.',
    ));
  }

  Future<void> _onUpdateOfficer(
    UpdateOfficerSubmitEvent event,
    Emitter<OfficerState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: OfficerActionStatus.submitting,
      actionType: OfficerActionType.update,
      clearActionMessage: true,
    ));

    final res = await updateOfficerUseCase(event.officer);
    if (res.failure != null || res.officer == null) {
      emit(state.copyWith(
        actionStatus: OfficerActionStatus.failure,
        actionType: OfficerActionType.update,
        actionMessage: res.failure?.message ?? 'Failed to update officer.',
      ));
      return;
    }

    var updatedOfficer = res.officer!;
    String? successMessage = res.message;

    if (event.profileImage != null) {
      final imgRes = await updateOfficerImageUseCase(
        id: updatedOfficer.id,
        profileImage: event.profileImage!,
      );
      if (imgRes.failure != null) {
        emit(state.copyWith(
          actionStatus: OfficerActionStatus.failure,
          actionType: OfficerActionType.update,
          officers: _syncUpdatedList(updatedOfficer),
          selectedOfficer: updatedOfficer,
          actionMessage: imgRes.failure!.message,
        ));
        return;
      }
      if (imgRes.officer != null) {
        updatedOfficer = imgRes.officer!;
      }
      successMessage = imgRes.message ?? successMessage;
    }

    emit(state.copyWith(
      status: OfficerViewStatus.loaded,
      actionStatus: OfficerActionStatus.success,
      actionType: OfficerActionType.update,
      officers: _syncUpdatedList(updatedOfficer),
      selectedOfficer: updatedOfficer,
      actionMessage: successMessage ?? 'Officer profile updated successfully.',
    ));
  }

  Future<void> _onUpdateOfficerImage(
    UpdateOfficerImageSubmitEvent event,
    Emitter<OfficerState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: OfficerActionStatus.submitting,
      actionType: OfficerActionType.updateImage,
      clearActionMessage: true,
    ));

    final res = await updateOfficerImageUseCase(
      id: event.id,
      profileImage: event.profileImage,
    );

    if (res.failure != null || res.officer == null) {
      emit(state.copyWith(
        actionStatus: OfficerActionStatus.failure,
        actionType: OfficerActionType.updateImage,
        actionMessage: res.failure?.message ?? 'Failed to update photo.',
      ));
      return;
    }

    final updated = res.officer!;
    emit(state.copyWith(
      actionStatus: OfficerActionStatus.success,
      actionType: OfficerActionType.updateImage,
      officers: _syncUpdatedList(updated),
      selectedOfficer: updated,
      actionMessage: res.message ?? 'Profile photo updated successfully.',
    ));
  }

  Future<void> _onDeleteOfficer(
    DeleteOfficerSubmitEvent event,
    Emitter<OfficerState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: OfficerActionStatus.submitting,
      actionType: OfficerActionType.delete,
      clearActionMessage: true,
    ));

    final res = await deleteOfficerUseCase(event.id);
    if (!res.success || res.failure != null) {
      emit(state.copyWith(
        actionStatus: OfficerActionStatus.failure,
        actionType: OfficerActionType.delete,
        actionMessage: res.failure?.message ?? 'Failed to delete officer.',
      ));
      return;
    }

    final updatedList =
        state.officers.where((officer) => officer.id != event.id).toList();
    final shouldClearSelected = state.selectedOfficer?.id == event.id;

    emit(state.copyWith(
      status: OfficerViewStatus.loaded,
      actionStatus: OfficerActionStatus.success,
      actionType: OfficerActionType.delete,
      officers: updatedList,
      clearSelectedOfficer: shouldClearSelected,
      total: state.total > 0 ? state.total - 1 : 0,
      actionMessage: res.message ?? 'Officer deleted successfully.',
    ));
  }

  bool _matchesFilter(OfficerEntity officer) {
    if (state.statusFilter == null || state.statusFilter!.isEmpty) {
      return true;
    }
    return officer.apiStatus == state.statusFilter;
  }

  List<OfficerEntity> _syncUpdatedList(OfficerEntity updated) {
    if (!_matchesFilter(updated)) {
      return state.officers.where((e) => e.id != updated.id).toList();
    }
    return _upsertInList(state.officers, updated);
  }

  List<OfficerEntity> _upsertInList(
    List<OfficerEntity> list,
    OfficerEntity item,
  ) {
    final idx = list.indexWhere((e) => e.id == item.id);
    if (idx == -1) return list;
    final copy = List<OfficerEntity>.from(list);
    copy[idx] = item;
    return copy;
  }
}
