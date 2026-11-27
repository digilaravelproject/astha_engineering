import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/features/admin/customers/domain/entities/customer_entity.dart';
import 'package:astha_engineering/features/admin/customers/domain/usecases/customer_usecases.dart';

import '../../domain/entities/site_entity.dart';
import '../../domain/entities/state_entity.dart';
import '../../domain/repositories/site_repository.dart';
import '../../domain/usecases/site_usecases.dart';

// ==================== EVENTS ====================

abstract class SiteEvent extends Equatable {
  const SiteEvent();

  @override
  List<Object?> get props => [];
}

class LoadSitesEvent extends SiteEvent {
  final String? statusFilter;
  final bool refresh;
  final Completer<void>? completer;

  const LoadSitesEvent({
    this.statusFilter,
    this.refresh = false,
    this.completer,
  });

  @override
  List<Object?> get props => [statusFilter, refresh];
}

class LoadMoreSitesEvent extends SiteEvent {
  const LoadMoreSitesEvent();
}

class SearchSitesEvent extends SiteEvent {
  final String query;

  const SearchSitesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterSitesByStatusEvent extends SiteEvent {
  final String? status;

  const FilterSitesByStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}

class LoadSiteDetailsEvent extends SiteEvent {
  final String id;
  final Completer<void>? completer;

  const LoadSiteDetailsEvent(this.id, {this.completer});

  @override
  List<Object?> get props => [id];
}

class LoadSiteFormOptionsEvent extends SiteEvent {
  final bool forceRefresh;

  const LoadSiteFormOptionsEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class CreateSiteSubmitEvent extends SiteEvent {
  final SiteEntity site;

  const CreateSiteSubmitEvent(this.site);

  @override
  List<Object?> get props => [site];
}

class UpdateSiteSubmitEvent extends SiteEvent {
  final SiteEntity site;

  const UpdateSiteSubmitEvent(this.site);

  @override
  List<Object?> get props => [site];
}

class DeleteSiteSubmitEvent extends SiteEvent {
  final String id;

  const DeleteSiteSubmitEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// ==================== STATE ====================

enum SiteViewStatus {
  initial,
  loading,
  loadingMore,
  loaded,
  error,
}

enum SiteActionStatus {
  idle,
  submitting,
  success,
  failure,
}

enum SiteActionType {
  none,
  create,
  update,
  delete,
}

class SiteState extends Equatable {
  final SiteViewStatus status;
  final SiteActionStatus actionStatus;
  final SiteActionType actionType;
  final List<SiteEntity> sites;
  final List<StateEntity> states;
  final List<CustomerEntity> customerOptions;
  final bool isFormOptionsLoading;
  final String? formOptionsError;
  final SiteEntity? selectedSite;
  final bool isDetailLoading;
  final String searchQuery;
  final String? statusFilter;
  final int currentPage;
  final int lastPage;
  final int total;
  final String? errorMessage;
  final String? actionMessage;

  const SiteState({
    this.status = SiteViewStatus.initial,
    this.actionStatus = SiteActionStatus.idle,
    this.actionType = SiteActionType.none,
    this.sites = const [],
    this.states = const [],
    this.customerOptions = const [],
    this.isFormOptionsLoading = false,
    this.formOptionsError,
    this.selectedSite,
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
  bool get isSubmitting => actionStatus == SiteActionStatus.submitting;

  SiteState copyWith({
    SiteViewStatus? status,
    SiteActionStatus? actionStatus,
    SiteActionType? actionType,
    List<SiteEntity>? sites,
    List<StateEntity>? states,
    List<CustomerEntity>? customerOptions,
    bool? isFormOptionsLoading,
    String? formOptionsError,
    bool clearFormOptionsError = false,
    SiteEntity? selectedSite,
    bool clearSelectedSite = false,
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
    return SiteState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      sites: sites ?? this.sites,
      states: states ?? this.states,
      customerOptions: customerOptions ?? this.customerOptions,
      isFormOptionsLoading: isFormOptionsLoading ?? this.isFormOptionsLoading,
      formOptionsError: clearFormOptionsError
          ? null
          : (formOptionsError ?? this.formOptionsError),
      selectedSite:
          clearSelectedSite ? null : (selectedSite ?? this.selectedSite),
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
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
        sites,
        states,
        customerOptions,
        isFormOptionsLoading,
        formOptionsError,
        selectedSite,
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

class SiteBloc extends Bloc<SiteEvent, SiteState> {
  final GetSitesUseCase getSitesUseCase;
  final SearchSitesUseCase searchSitesUseCase;
  final GetSiteByIdUseCase getSiteByIdUseCase;
  final AddSiteUseCase addSiteUseCase;
  final UpdateSiteUseCase updateSiteUseCase;
  final DeleteSiteUseCase deleteSiteUseCase;
  final GetStatesUseCase getStatesUseCase;
  final GetCustomersUseCase getCustomersUseCase;

  static const int _perPage = 15;

  SiteBloc({
    required this.getSitesUseCase,
    required this.searchSitesUseCase,
    required this.getSiteByIdUseCase,
    required this.addSiteUseCase,
    required this.updateSiteUseCase,
    required this.deleteSiteUseCase,
    required this.getStatesUseCase,
    required this.getCustomersUseCase,
  }) : super(const SiteState()) {
    on<LoadSitesEvent>(_onLoadSites);
    on<LoadMoreSitesEvent>(_onLoadMoreSites);
    on<SearchSitesEvent>(_onSearchSites);
    on<FilterSitesByStatusEvent>(_onFilterByStatus);
    on<LoadSiteDetailsEvent>(_onLoadSiteDetails);
    on<LoadSiteFormOptionsEvent>(_onLoadFormOptions);
    on<CreateSiteSubmitEvent>(_onCreateSite);
    on<UpdateSiteSubmitEvent>(_onUpdateSite);
    on<DeleteSiteSubmitEvent>(_onDeleteSite);
  }

  Future<void> _onLoadSites(
    LoadSitesEvent event,
    Emitter<SiteState> emit,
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

  Future<void> _onSearchSites(
    SearchSitesEvent event,
    Emitter<SiteState> emit,
  ) async {
    await _fetchPage(
      emit,
      page: 1,
      query: event.query.trim(),
      statusFilter: state.statusFilter,
    );
  }

  Future<void> _onFilterByStatus(
    FilterSitesByStatusEvent event,
    Emitter<SiteState> emit,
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

  Future<void> _onLoadMoreSites(
    LoadMoreSitesEvent event,
    Emitter<SiteState> emit,
  ) async {
    if (!state.hasMore ||
        state.status == SiteViewStatus.loading ||
        state.status == SiteViewStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(
      status: SiteViewStatus.loadingMore,
      actionStatus: SiteActionStatus.idle,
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
        status: SiteViewStatus.loaded,
        actionStatus: SiteActionStatus.failure,
        actionType: SiteActionType.none,
        actionMessage: result.failure!.message,
      ));
      return;
    }

    final merged = List<SiteEntity>.from(state.sites);
    for (final item in result.sites) {
      final idx = merged.indexWhere((e) => e.id == item.id);
      if (idx == -1) {
        merged.add(item);
      } else {
        merged[idx] = item;
      }
    }

    emit(state.copyWith(
      status: SiteViewStatus.loaded,
      sites: merged,
      currentPage: result.currentPage,
      lastPage: result.lastPage,
      total: result.total,
    ));
  }

  Future<void> _fetchPage(
    Emitter<SiteState> emit, {
    required int page,
    required String query,
    String? statusFilter,
    bool forceClearStatusFilter = false,
    bool isRefresh = false,
  }) async {
    emit(state.copyWith(
      status: (isRefresh && state.sites.isNotEmpty)
          ? state.status
          : SiteViewStatus.loading,
      actionStatus: SiteActionStatus.idle,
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
        status: SiteViewStatus.error,
        errorMessage: result.failure!.message,
      ));
      return;
    }

    emit(state.copyWith(
      status: SiteViewStatus.loaded,
      sites: result.sites,
      currentPage: result.currentPage,
      lastPage: result.lastPage,
      total: result.total,
      clearErrorMessage: true,
    ));
  }

  Future<SiteListResult> _executeFetch({
    required String query,
    String? statusFilter,
    required int page,
  }) {
    if (query.isNotEmpty) {
      return searchSitesUseCase(
        query: query,
        status: statusFilter,
        page: page,
        perPage: _perPage,
      );
    }
    return getSitesUseCase(
      status: statusFilter,
      page: page,
      perPage: _perPage,
    );
  }

  Future<void> _onLoadSiteDetails(
    LoadSiteDetailsEvent event,
    Emitter<SiteState> emit,
  ) async {
    try {
      emit(state.copyWith(
        isDetailLoading: true,
        actionStatus: SiteActionStatus.idle,
        clearErrorMessage: true,
      ));

      final res = await getSiteByIdUseCase(event.id);
      if (res.failure != null || res.site == null) {
        emit(state.copyWith(
          isDetailLoading: false,
          errorMessage: res.failure?.message ?? 'Failed to load site details.',
        ));
        return;
      }

      final updatedList = _upsertInList(state.sites, res.site!);
      emit(state.copyWith(
        isDetailLoading: false,
        selectedSite: res.site,
        sites: updatedList,
        clearErrorMessage: true,
      ));
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onLoadFormOptions(
    LoadSiteFormOptionsEvent event,
    Emitter<SiteState> emit,
  ) async {
    emit(state.copyWith(
      isFormOptionsLoading: true,
      clearFormOptionsError: true,
    ));

    final shouldFetchStates = event.forceRefresh || state.states.isEmpty;
    final results = await Future.wait([
      shouldFetchStates ? getStatesUseCase() : Future.value(null),
      getCustomersUseCase(page: 1, perPage: 100),
    ]);

    final statesRes =
        results[0] as ({List<StateEntity> states, dynamic failure})?;
    final customersRes = results[1] as ({
      List<CustomerEntity> customers,
      int currentPage,
      int lastPage,
      int total,
      dynamic failure,
    });

    final loadedStates = statesRes != null ? statesRes.states : state.states;
    final loadedCustomers = customersRes.failure == null
        ? customersRes.customers
        : state.customerOptions;

    String? errMsg;
    if (statesRes?.failure != null) {
      errMsg = statesRes!.failure.message as String?;
    } else if (customersRes.failure != null) {
      errMsg = customersRes.failure.message as String?;
    }

    emit(state.copyWith(
      isFormOptionsLoading: false,
      states: loadedStates,
      customerOptions: loadedCustomers,
      formOptionsError: errMsg,
      clearFormOptionsError: errMsg == null,
    ));
  }

  Future<void> _onCreateSite(
    CreateSiteSubmitEvent event,
    Emitter<SiteState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: SiteActionStatus.submitting,
      actionType: SiteActionType.create,
      clearActionMessage: true,
    ));

    final res = await addSiteUseCase(event.site);
    if (res.failure != null || res.site == null) {
      emit(state.copyWith(
        actionStatus: SiteActionStatus.failure,
        actionType: SiteActionType.create,
        actionMessage: res.failure?.message ?? 'Failed to add site.',
      ));
      return;
    }

    final created = res.site!;
    final updatedList = _matchesFilter(created)
        ? [created, ...state.sites.where((e) => e.id != created.id)]
        : state.sites;

    emit(state.copyWith(
      status: SiteViewStatus.loaded,
      actionStatus: SiteActionStatus.success,
      actionType: SiteActionType.create,
      sites: updatedList,
      selectedSite: created,
      total: state.total + 1,
      actionMessage: res.message ?? 'Site created successfully.',
    ));
  }

  Future<void> _onUpdateSite(
    UpdateSiteSubmitEvent event,
    Emitter<SiteState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: SiteActionStatus.submitting,
      actionType: SiteActionType.update,
      clearActionMessage: true,
    ));

    final res = await updateSiteUseCase(event.site);
    if (res.failure != null || res.site == null) {
      emit(state.copyWith(
        actionStatus: SiteActionStatus.failure,
        actionType: SiteActionType.update,
        actionMessage: res.failure?.message ?? 'Failed to update site.',
      ));
      return;
    }

    final updated = res.site!;
    emit(state.copyWith(
      status: SiteViewStatus.loaded,
      actionStatus: SiteActionStatus.success,
      actionType: SiteActionType.update,
      sites: _syncUpdatedList(updated),
      selectedSite: updated,
      actionMessage: res.message ?? 'Site updated successfully.',
    ));
  }

  Future<void> _onDeleteSite(
    DeleteSiteSubmitEvent event,
    Emitter<SiteState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: SiteActionStatus.submitting,
      actionType: SiteActionType.delete,
      clearActionMessage: true,
    ));

    final res = await deleteSiteUseCase(event.id);
    if (!res.success || res.failure != null) {
      emit(state.copyWith(
        actionStatus: SiteActionStatus.failure,
        actionType: SiteActionType.delete,
        actionMessage: res.failure?.message ?? 'Failed to delete site.',
      ));
      return;
    }

    final updatedList =
        state.sites.where((site) => site.id != event.id).toList();
    final shouldClearSelected = state.selectedSite?.id == event.id;

    emit(state.copyWith(
      status: SiteViewStatus.loaded,
      actionStatus: SiteActionStatus.success,
      actionType: SiteActionType.delete,
      sites: updatedList,
      clearSelectedSite: shouldClearSelected,
      total: state.total > 0 ? state.total - 1 : 0,
      actionMessage: res.message ?? 'Site deleted successfully.',
    ));
  }

  bool _matchesFilter(SiteEntity site) {
    if (state.statusFilter == null || state.statusFilter!.isEmpty) {
      return true;
    }
    return site.apiStatus == state.statusFilter;
  }

  List<SiteEntity> _syncUpdatedList(SiteEntity updated) {
    if (!_matchesFilter(updated)) {
      return state.sites.where((e) => e.id != updated.id).toList();
    }
    return _upsertInList(state.sites, updated);
  }

  List<SiteEntity> _upsertInList(
    List<SiteEntity> list,
    SiteEntity item,
  ) {
    final idx = list.indexWhere((e) => e.id == item.id);
    if (idx == -1) return list;
    final copy = List<SiteEntity>.from(list);
    copy[idx] = item;
    return copy;
  }
}
