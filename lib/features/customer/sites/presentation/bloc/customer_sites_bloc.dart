import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:astha_engineering/features/admin/sites/domain/entities/site_entity.dart';
import '../../domain/usecases/customer_sites_usecases.dart';

// EVENTS
abstract class CustomerSitesEvent extends Equatable {
  const CustomerSitesEvent();
  @override
  List<Object?> get props => [];
}

class LoadMySitesEvent extends CustomerSitesEvent {
  final bool refresh;
  final Completer<void>? completer;

  const LoadMySitesEvent({this.refresh = false, this.completer});

  @override
  List<Object?> get props => [refresh];
}

class LoadMoreMySitesEvent extends CustomerSitesEvent {
  const LoadMoreMySitesEvent();
}

class SearchMySitesEvent extends CustomerSitesEvent {
  final String query;
  const SearchMySitesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterMySitesByStatusEvent extends CustomerSitesEvent {
  final String? status;
  const FilterMySitesByStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}

class LoadMySiteDetailsEvent extends CustomerSitesEvent {
  final String siteId;
  final Completer<void>? completer;
  const LoadMySiteDetailsEvent(this.siteId, {this.completer});

  @override
  List<Object?> get props => [siteId];
}

// STATES
abstract class CustomerSitesState extends Equatable {
  const CustomerSitesState();
  @override
  List<Object?> get props => [];
}

class CustomerSitesInitialState extends CustomerSitesState {}

class CustomerSitesLoadingState extends CustomerSitesState {}

class CustomerSitesLoadedState extends CustomerSitesState {
  final List<SiteEntity> sites;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String? statusFilter;
  final SiteEntity? selectedSite;
  final bool isDetailLoading;
  final String? detailErrorMessage;

  const CustomerSitesLoadedState({
    required this.sites,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.statusFilter,
    this.selectedSite,
    this.isDetailLoading = false,
    this.detailErrorMessage,
  });

  List<SiteEntity> get filteredSites {
    return sites.where((s) {
      if (statusFilter != null) {
        if (statusFilter == 'active' && !s.isActive) return false;
        if (statusFilter == 'inactive' && s.isActive) return false;
      }
      if (searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        final matchesName = s.name.toLowerCase().contains(q);
        final matchesAddress = s.address.toLowerCase().contains(q);
        final matchesState = s.state.toLowerCase().contains(q);
        final matchesCustomer = s.customerName.toLowerCase().contains(q);
        if (!matchesName &&
            !matchesAddress &&
            !matchesState &&
            !matchesCustomer) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  CustomerSitesLoadedState copyWith({
    List<SiteEntity>? sites,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? Function()? statusFilter,
    SiteEntity? selectedSite,
    bool? isDetailLoading,
    String? Function()? detailErrorMessage,
  }) {
    return CustomerSitesLoadedState(
      sites: sites ?? this.sites,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          statusFilter != null ? statusFilter() : this.statusFilter,
      selectedSite: selectedSite ?? this.selectedSite,
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      detailErrorMessage: detailErrorMessage != null
          ? detailErrorMessage()
          : this.detailErrorMessage,
    );
  }

  @override
  List<Object?> get props => [
        sites,
        currentPage,
        lastPage,
        total,
        hasMore,
        isLoadingMore,
        searchQuery,
        statusFilter,
        selectedSite,
        isDetailLoading,
        detailErrorMessage,
      ];
}

class CustomerSiteDetailsLoadedState extends CustomerSitesState {
  final SiteEntity site;
  const CustomerSiteDetailsLoadedState(this.site);

  @override
  List<Object?> get props => [site];
}

class CustomerSitesErrorState extends CustomerSitesState {
  final String message;
  const CustomerSitesErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC
class CustomerSitesBloc
    extends Bloc<CustomerSitesEvent, CustomerSitesState> {
  final GetMySitesUseCase getMySitesUseCase;
  final GetMySiteByIdUseCase getMySiteByIdUseCase;

  CustomerSitesBloc({
    required this.getMySitesUseCase,
    required this.getMySiteByIdUseCase,
  }) : super(CustomerSitesInitialState()) {
    on<LoadMySitesEvent>((event, emit) async {
      try {
        if (!event.refresh || state is! CustomerSitesLoadedState) {
          emit(CustomerSitesLoadingState());
        }
        final result = await getMySitesUseCase(page: 1);
        final currentQuery =
            state is CustomerSitesLoadedState
                ? (state as CustomerSitesLoadedState).searchQuery
                : '';
        final currentFilter =
            state is CustomerSitesLoadedState
                ? (state as CustomerSitesLoadedState).statusFilter
                : null;
        emit(CustomerSitesLoadedState(
          sites: result.sites,
          currentPage: result.currentPage,
          lastPage: result.lastPage,
          total: result.total,
          hasMore: result.currentPage < result.lastPage,
          searchQuery: currentQuery,
          statusFilter: currentFilter,
        ));
      } catch (e) {
        if (!event.refresh || state is! CustomerSitesLoadedState) {
          emit(CustomerSitesErrorState(e.toString()));
        }
      } finally {
        if (event.completer?.isCompleted == false) {
          event.completer?.complete();
        }
      }
    });

    on<LoadMoreMySitesEvent>((event, emit) async {
      final current = state;
      if (current is! CustomerSitesLoadedState ||
          !current.hasMore ||
          current.isLoadingMore) {
        return;
      }
      try {
        emit(current.copyWith(isLoadingMore: true));
        final nextPage = current.currentPage + 1;
        final result = await getMySitesUseCase(page: nextPage);
        final combined = [...current.sites, ...result.sites];
        emit(current.copyWith(
          sites: combined,
          currentPage: result.currentPage,
          lastPage: result.lastPage,
          total: result.total,
          hasMore: result.currentPage < result.lastPage,
          isLoadingMore: false,
        ));
      } catch (_) {
        emit(current.copyWith(isLoadingMore: false));
      }
    });

    on<SearchMySitesEvent>((event, emit) {
      if (state is CustomerSitesLoadedState) {
        emit((state as CustomerSitesLoadedState)
            .copyWith(searchQuery: event.query.trim()));
      }
    });

    on<FilterMySitesByStatusEvent>((event, emit) {
      if (state is CustomerSitesLoadedState) {
        emit((state as CustomerSitesLoadedState)
            .copyWith(statusFilter: () => event.status));
      }
    });

    on<LoadMySiteDetailsEvent>((event, emit) async {
      final current = state;
      final existingSites =
          current is CustomerSitesLoadedState ? current.sites : <SiteEntity>[];
      final currentPage =
          current is CustomerSitesLoadedState ? current.currentPage : 1;
      final lastPage =
          current is CustomerSitesLoadedState ? current.lastPage : 1;
      final total = current is CustomerSitesLoadedState ? current.total : 0;
      final query =
          current is CustomerSitesLoadedState ? current.searchQuery : '';
      final filter =
          current is CustomerSitesLoadedState ? current.statusFilter : null;
      final preSelected = current is CustomerSitesLoadedState
          ? current.selectedSite
          : (current is CustomerSiteDetailsLoadedState ? current.site : null);

      if (current is CustomerSitesLoadedState) {
        emit(current.copyWith(
          isDetailLoading: true,
          detailErrorMessage: () => null,
        ));
      } else {
        emit(CustomerSitesLoadedState(
          sites: existingSites,
          currentPage: currentPage,
          lastPage: lastPage,
          total: total,
          searchQuery: query,
          statusFilter: filter,
          selectedSite: preSelected,
          isDetailLoading: true,
        ));
      }

      try {
        final site = await getMySiteByIdUseCase(event.siteId);
        final updated = state;
        if (updated is CustomerSitesLoadedState) {
          emit(updated.copyWith(
            selectedSite: site,
            isDetailLoading: false,
            detailErrorMessage: () => null,
          ));
        } else {
          emit(CustomerSitesLoadedState(
            sites: existingSites,
            currentPage: currentPage,
            lastPage: lastPage,
            total: total,
            searchQuery: query,
            statusFilter: filter,
            selectedSite: site,
            isDetailLoading: false,
          ));
        }
      } catch (e) {
        final updated = state;
        if (updated is CustomerSitesLoadedState) {
          emit(updated.copyWith(
            isDetailLoading: false,
            detailErrorMessage: () => e.toString(),
          ));
        } else {
          emit(CustomerSitesErrorState(e.toString()));
        }
      } finally {
        if (event.completer?.isCompleted == false) {
          event.completer?.complete();
        }
      }
    });
  }
}
