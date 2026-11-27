import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';

import '../../domain/entities/customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../domain/usecases/customer_usecases.dart';

// ==================== EVENTS ====================

abstract class CustomerEvent extends Equatable {
  const CustomerEvent();

  @override
  List<Object?> get props => [];
}

class LoadCustomersEvent extends CustomerEvent {
  final String? statusFilter;
  final bool refresh;
  final Completer<void>? completer;

  const LoadCustomersEvent({
    this.statusFilter,
    this.refresh = false,
    this.completer,
  });

  @override
  List<Object?> get props => [statusFilter, refresh];
}

class LoadMoreCustomersEvent extends CustomerEvent {
  const LoadMoreCustomersEvent();
}

class SearchCustomersEvent extends CustomerEvent {
  final String query;

  const SearchCustomersEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterCustomersByStatusEvent extends CustomerEvent {
  final String? status;

  const FilterCustomersByStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}

class LoadCustomerDetailsEvent extends CustomerEvent {
  final String id;
  final Completer<void>? completer;

  const LoadCustomerDetailsEvent(this.id, {this.completer});

  @override
  List<Object?> get props => [id];
}

class LoadCustomerSitesEvent extends CustomerEvent {
  final String customerId;
  final bool refresh;
  final Completer<void>? completer;

  const LoadCustomerSitesEvent(
    this.customerId, {
    this.refresh = false,
    this.completer,
  });

  @override
  List<Object?> get props => [customerId, refresh];
}

class LoadMoreCustomerSitesEvent extends CustomerEvent {
  final String customerId;

  const LoadMoreCustomerSitesEvent(this.customerId);

  @override
  List<Object?> get props => [customerId];
}

class CreateCustomerSubmitEvent extends CustomerEvent {
  final CustomerEntity customer;

  const CreateCustomerSubmitEvent(this.customer);

  @override
  List<Object?> get props => [customer];
}

class UpdateCustomerSubmitEvent extends CustomerEvent {
  final CustomerEntity customer;

  const UpdateCustomerSubmitEvent(this.customer);

  @override
  List<Object?> get props => [customer];
}

class DeleteCustomerSubmitEvent extends CustomerEvent {
  final String id;

  const DeleteCustomerSubmitEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// ==================== STATE ====================

enum CustomerViewStatus {
  initial,
  loading,
  loadingMore,
  loaded,
  error,
}

enum CustomerActionStatus {
  idle,
  submitting,
  success,
  failure,
}

enum CustomerActionType {
  none,
  create,
  update,
  delete,
}

class CustomerState extends Equatable {
  final CustomerViewStatus status;
  final CustomerActionStatus actionStatus;
  final CustomerActionType actionType;
  final List<CustomerEntity> customers;
  final CustomerEntity? selectedCustomer;
  final bool isDetailLoading;
  final List<SiteEntity> customerSites;
  final bool isCustomerSitesLoading;
  final bool isCustomerSitesLoadingMore;
  final String? customerSitesError;
  final int customerSitesPage;
  final int customerSitesLastPage;
  final int customerSitesTotal;
  final String searchQuery;
  final String? statusFilter;
  final int currentPage;
  final int lastPage;
  final int total;
  final String? errorMessage;
  final String? actionMessage;

  const CustomerState({
    this.status = CustomerViewStatus.initial,
    this.actionStatus = CustomerActionStatus.idle,
    this.actionType = CustomerActionType.none,
    this.customers = const [],
    this.selectedCustomer,
    this.isDetailLoading = false,
    this.customerSites = const [],
    this.isCustomerSitesLoading = false,
    this.isCustomerSitesLoadingMore = false,
    this.customerSitesError,
    this.customerSitesPage = 1,
    this.customerSitesLastPage = 1,
    this.customerSitesTotal = 0,
    this.searchQuery = '',
    this.statusFilter,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.errorMessage,
    this.actionMessage,
  });

  bool get hasMore => currentPage < lastPage;
  bool get hasMoreCustomerSites => customerSitesPage < customerSitesLastPage;
  bool get isSubmitting => actionStatus == CustomerActionStatus.submitting;

  CustomerState copyWith({
    CustomerViewStatus? status,
    CustomerActionStatus? actionStatus,
    CustomerActionType? actionType,
    List<CustomerEntity>? customers,
    CustomerEntity? selectedCustomer,
    bool clearSelectedCustomer = false,
    bool? isDetailLoading,
    List<SiteEntity>? customerSites,
    bool? isCustomerSitesLoading,
    bool? isCustomerSitesLoadingMore,
    String? customerSitesError,
    bool clearCustomerSitesError = false,
    int? customerSitesPage,
    int? customerSitesLastPage,
    int? customerSitesTotal,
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
    return CustomerState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      customers: customers ?? this.customers,
      selectedCustomer:
          clearSelectedCustomer ? null : (selectedCustomer ?? this.selectedCustomer),
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      customerSites: customerSites ?? this.customerSites,
      isCustomerSitesLoading:
          isCustomerSitesLoading ?? this.isCustomerSitesLoading,
      isCustomerSitesLoadingMore:
          isCustomerSitesLoadingMore ?? this.isCustomerSitesLoadingMore,
      customerSitesError: clearCustomerSitesError
          ? null
          : (customerSitesError ?? this.customerSitesError),
      customerSitesPage: customerSitesPage ?? this.customerSitesPage,
      customerSitesLastPage:
          customerSitesLastPage ?? this.customerSitesLastPage,
      customerSitesTotal: customerSitesTotal ?? this.customerSitesTotal,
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
        customers,
        selectedCustomer,
        isDetailLoading,
        customerSites,
        isCustomerSitesLoading,
        isCustomerSitesLoadingMore,
        customerSitesError,
        customerSitesPage,
        customerSitesLastPage,
        customerSitesTotal,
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

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final GetCustomersUseCase getCustomersUseCase;
  final SearchCustomersUseCase searchCustomersUseCase;
  final GetCustomerByIdUseCase getCustomerByIdUseCase;
  final GetCustomerSitesUseCase getCustomerSitesUseCase;
  final AddCustomerUseCase addCustomerUseCase;
  final UpdateCustomerUseCase updateCustomerUseCase;
  final DeleteCustomerUseCase deleteCustomerUseCase;

  static const int _perPage = 15;

  CustomerBloc({
    required this.getCustomersUseCase,
    required this.searchCustomersUseCase,
    required this.getCustomerByIdUseCase,
    required this.getCustomerSitesUseCase,
    required this.addCustomerUseCase,
    required this.updateCustomerUseCase,
    required this.deleteCustomerUseCase,
  }) : super(const CustomerState()) {
    on<LoadCustomersEvent>(_onLoadCustomers);
    on<LoadMoreCustomersEvent>(_onLoadMoreCustomers);
    on<SearchCustomersEvent>(_onSearchCustomers);
    on<FilterCustomersByStatusEvent>(_onFilterByStatus);
    on<LoadCustomerDetailsEvent>(_onLoadCustomerDetails);
    on<LoadCustomerSitesEvent>(_onLoadCustomerSites);
    on<LoadMoreCustomerSitesEvent>(_onLoadMoreCustomerSites);
    on<CreateCustomerSubmitEvent>(_onCreateCustomer);
    on<UpdateCustomerSubmitEvent>(_onUpdateCustomer);
    on<DeleteCustomerSubmitEvent>(_onDeleteCustomer);
  }

  Future<void> _onLoadCustomers(
    LoadCustomersEvent event,
    Emitter<CustomerState> emit,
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

  Future<void> _onSearchCustomers(
    SearchCustomersEvent event,
    Emitter<CustomerState> emit,
  ) async {
    await _fetchPage(
      emit,
      page: 1,
      query: event.query.trim(),
      statusFilter: state.statusFilter,
    );
  }

  Future<void> _onFilterByStatus(
    FilterCustomersByStatusEvent event,
    Emitter<CustomerState> emit,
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

  Future<void> _onLoadMoreCustomers(
    LoadMoreCustomersEvent event,
    Emitter<CustomerState> emit,
  ) async {
    if (!state.hasMore ||
        state.status == CustomerViewStatus.loading ||
        state.status == CustomerViewStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(
      status: CustomerViewStatus.loadingMore,
      actionStatus: CustomerActionStatus.idle,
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
        status: CustomerViewStatus.loaded,
        actionStatus: CustomerActionStatus.failure,
        actionType: CustomerActionType.none,
        actionMessage: result.failure!.message,
      ));
      return;
    }

    final merged = List<CustomerEntity>.from(state.customers);
    for (final item in result.customers) {
      final idx = merged.indexWhere((e) => e.id == item.id);
      if (idx == -1) {
        merged.add(item);
      } else {
        merged[idx] = item;
      }
    }

    emit(state.copyWith(
      status: CustomerViewStatus.loaded,
      customers: merged,
      currentPage: result.currentPage,
      lastPage: result.lastPage,
      total: result.total,
    ));
  }

  Future<void> _fetchPage(
    Emitter<CustomerState> emit, {
    required int page,
    required String query,
    String? statusFilter,
    bool forceClearStatusFilter = false,
    bool isRefresh = false,
  }) async {
    emit(state.copyWith(
      status: (isRefresh && state.customers.isNotEmpty)
          ? state.status
          : CustomerViewStatus.loading,
      actionStatus: CustomerActionStatus.idle,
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
        status: CustomerViewStatus.error,
        errorMessage: result.failure!.message,
      ));
      return;
    }

    emit(state.copyWith(
      status: CustomerViewStatus.loaded,
      customers: result.customers,
      currentPage: result.currentPage,
      lastPage: result.lastPage,
      total: result.total,
      clearErrorMessage: true,
    ));
  }

  Future<CustomerListResult> _executeFetch({
    required String query,
    String? statusFilter,
    required int page,
  }) {
    if (query.isNotEmpty) {
      return searchCustomersUseCase(
        query: query,
        status: statusFilter,
        page: page,
        perPage: _perPage,
      );
    }
    return getCustomersUseCase(
      status: statusFilter,
      page: page,
      perPage: _perPage,
    );
  }

  Future<void> _onLoadCustomerDetails(
    LoadCustomerDetailsEvent event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      emit(state.copyWith(
        isDetailLoading: true,
        actionStatus: CustomerActionStatus.idle,
        clearErrorMessage: true,
      ));

      final res = await getCustomerByIdUseCase(event.id);
      if (res.failure != null || res.customer == null) {
        emit(state.copyWith(
          isDetailLoading: false,
          errorMessage: res.failure?.message ?? 'Failed to load customer details.',
        ));
        return;
      }

      final updatedList = _upsertInList(state.customers, res.customer!);
      emit(state.copyWith(
        isDetailLoading: false,
        selectedCustomer: res.customer,
        customers: updatedList,
        clearErrorMessage: true,
      ));
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onLoadCustomerSites(
    LoadCustomerSitesEvent event,
    Emitter<CustomerState> emit,
  ) async {
    try {
      emit(state.copyWith(
        isCustomerSitesLoading: true,
        customerSites: event.refresh ? state.customerSites : const [],
        clearCustomerSitesError: true,
      ));

      final res = await getCustomerSitesUseCase(
        customerId: event.customerId,
        page: 1,
        perPage: _perPage,
      );

      if (res.failure != null) {
        emit(state.copyWith(
          isCustomerSitesLoading: false,
          customerSitesError: res.failure!.message,
        ));
        return;
      }

      emit(state.copyWith(
        isCustomerSitesLoading: false,
        customerSites: res.sites,
        customerSitesPage: res.currentPage,
        customerSitesLastPage: res.lastPage,
        customerSitesTotal: res.total,
        clearCustomerSitesError: true,
      ));
    } finally {
      if (event.completer?.isCompleted == false) {
        event.completer?.complete();
      }
    }
  }

  Future<void> _onLoadMoreCustomerSites(
    LoadMoreCustomerSitesEvent event,
    Emitter<CustomerState> emit,
  ) async {
    if (!state.hasMoreCustomerSites ||
        state.isCustomerSitesLoading ||
        state.isCustomerSitesLoadingMore) {
      return;
    }

    emit(state.copyWith(
      isCustomerSitesLoadingMore: true,
      clearCustomerSitesError: true,
    ));

    final nextPage = state.customerSitesPage + 1;
    final res = await getCustomerSitesUseCase(
      customerId: event.customerId,
      page: nextPage,
      perPage: _perPage,
    );

    if (res.failure != null) {
      emit(state.copyWith(
        isCustomerSitesLoadingMore: false,
        customerSitesError: res.failure!.message,
      ));
      return;
    }

    final merged = List<SiteEntity>.from(state.customerSites);
    for (final item in res.sites) {
      final idx = merged.indexWhere((e) => e.id == item.id);
      if (idx == -1) {
        merged.add(item);
      } else {
        merged[idx] = item;
      }
    }

    emit(state.copyWith(
      isCustomerSitesLoadingMore: false,
      customerSites: merged,
      customerSitesPage: res.currentPage,
      customerSitesLastPage: res.lastPage,
      customerSitesTotal: res.total,
    ));
  }

  Future<void> _onCreateCustomer(
    CreateCustomerSubmitEvent event,
    Emitter<CustomerState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: CustomerActionStatus.submitting,
      actionType: CustomerActionType.create,
      clearActionMessage: true,
    ));

    final res = await addCustomerUseCase(event.customer);
    if (res.failure != null || res.customer == null) {
      emit(state.copyWith(
        actionStatus: CustomerActionStatus.failure,
        actionType: CustomerActionType.create,
        actionMessage: res.failure?.message ?? 'Failed to create customer.',
      ));
      return;
    }

    final created = res.customer!;
    final updatedList = _matchesFilter(created)
        ? [created, ...state.customers.where((e) => e.id != created.id)]
        : state.customers;

    emit(state.copyWith(
      status: CustomerViewStatus.loaded,
      actionStatus: CustomerActionStatus.success,
      actionType: CustomerActionType.create,
      customers: updatedList,
      selectedCustomer: created,
      total: state.total + 1,
      actionMessage: res.message ?? 'Customer registered successfully.',
    ));
  }

  Future<void> _onUpdateCustomer(
    UpdateCustomerSubmitEvent event,
    Emitter<CustomerState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: CustomerActionStatus.submitting,
      actionType: CustomerActionType.update,
      clearActionMessage: true,
    ));

    final res = await updateCustomerUseCase(event.customer);
    if (res.failure != null || res.customer == null) {
      emit(state.copyWith(
        actionStatus: CustomerActionStatus.failure,
        actionType: CustomerActionType.update,
        actionMessage: res.failure?.message ?? 'Failed to update customer.',
      ));
      return;
    }

    final updated = res.customer!;
    emit(state.copyWith(
      status: CustomerViewStatus.loaded,
      actionStatus: CustomerActionStatus.success,
      actionType: CustomerActionType.update,
      customers: _syncUpdatedList(updated),
      selectedCustomer: updated,
      actionMessage: res.message ?? 'Customer updated successfully.',
    ));
  }

  Future<void> _onDeleteCustomer(
    DeleteCustomerSubmitEvent event,
    Emitter<CustomerState> emit,
  ) async {
    emit(state.copyWith(
      actionStatus: CustomerActionStatus.submitting,
      actionType: CustomerActionType.delete,
      clearActionMessage: true,
    ));

    final res = await deleteCustomerUseCase(event.id);
    if (!res.success || res.failure != null) {
      emit(state.copyWith(
        actionStatus: CustomerActionStatus.failure,
        actionType: CustomerActionType.delete,
        actionMessage: res.failure?.message ?? 'Failed to delete customer.',
      ));
      return;
    }

    final updatedList =
        state.customers.where((customer) => customer.id != event.id).toList();
    final shouldClearSelected = state.selectedCustomer?.id == event.id;

    emit(state.copyWith(
      status: CustomerViewStatus.loaded,
      actionStatus: CustomerActionStatus.success,
      actionType: CustomerActionType.delete,
      customers: updatedList,
      clearSelectedCustomer: shouldClearSelected,
      total: state.total > 0 ? state.total - 1 : 0,
      actionMessage: res.message ?? 'Customer deleted successfully.',
    ));
  }

  bool _matchesFilter(CustomerEntity customer) {
    if (state.statusFilter == null || state.statusFilter!.isEmpty) {
      return true;
    }
    return customer.apiStatus == state.statusFilter;
  }

  List<CustomerEntity> _syncUpdatedList(CustomerEntity updated) {
    if (!_matchesFilter(updated)) {
      return state.customers.where((e) => e.id != updated.id).toList();
    }
    return _upsertInList(state.customers, updated);
  }

  List<CustomerEntity> _upsertInList(
    List<CustomerEntity> list,
    CustomerEntity item,
  ) {
    final idx = list.indexWhere((e) => e.id == item.id);
    if (idx == -1) return list;
    final copy = List<CustomerEntity>.from(list);
    copy[idx] = item;
    return copy;
  }
}
