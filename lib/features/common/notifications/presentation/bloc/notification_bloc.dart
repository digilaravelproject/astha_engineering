import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/notification_usecases.dart';

// ==================== EVENTS ====================

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotificationsEvent extends NotificationEvent {
  final bool? unreadOnly;
  final bool refresh;
  final Completer<void>? completer;

  const LoadNotificationsEvent({
    this.unreadOnly,
    this.refresh = false,
    this.completer,
  });

  @override
  List<Object?> get props => [unreadOnly, refresh];
}

class LoadMoreNotificationsEvent extends NotificationEvent {
  const LoadMoreNotificationsEvent();
}

class FilterNotificationsEvent extends NotificationEvent {
  final bool unreadOnly;

  const FilterNotificationsEvent(this.unreadOnly);

  @override
  List<Object?> get props => [unreadOnly];
}

class LoadNotificationDetailsEvent extends NotificationEvent {
  final String id;
  final Completer<void>? completer;

  const LoadNotificationDetailsEvent(this.id, {this.completer});

  @override
  List<Object?> get props => [id];
}

class MarkNotificationReadEvent extends NotificationEvent {
  final String id;

  const MarkNotificationReadEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class MarkAllNotificationsReadEvent extends NotificationEvent {
  const MarkAllNotificationsReadEvent();
}

// ==================== STATE ====================

enum NotificationViewStatus {
  initial,
  loading,
  loadingMore,
  loaded,
  error,
}

enum NotificationActionStatus {
  idle,
  submitting,
  success,
  failure,
}

enum NotificationActionType {
  none,
  markRead,
  markAllRead,
}

class NotificationState extends Equatable {
  final NotificationViewStatus status;
  final NotificationActionStatus actionStatus;
  final NotificationActionType actionType;
  final List<NotificationItemEntity> notifications;
  final NotificationItemEntity? selectedNotification;
  final bool isDetailLoading;
  final String? detailError;
  final bool unreadOnly;
  final int currentPage;
  final int lastPage;
  final int total;
  final int unreadCount;
  final String? errorMessage;
  final String? actionMessage;

  const NotificationState({
    this.status = NotificationViewStatus.initial,
    this.actionStatus = NotificationActionStatus.idle,
    this.actionType = NotificationActionType.none,
    this.notifications = const [],
    this.selectedNotification,
    this.isDetailLoading = false,
    this.detailError,
    this.unreadOnly = false,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.unreadCount = 0,
    this.errorMessage,
    this.actionMessage,
  });

  bool get hasMore => currentPage < lastPage;
  bool get isSubmitting => actionStatus == NotificationActionStatus.submitting;
  bool get hasLoadedOnce =>
      status == NotificationViewStatus.loaded ||
      status == NotificationViewStatus.loadingMore ||
      notifications.isNotEmpty;

  NotificationState copyWith({
    NotificationViewStatus? status,
    NotificationActionStatus? actionStatus,
    NotificationActionType? actionType,
    List<NotificationItemEntity>? notifications,
    NotificationItemEntity? selectedNotification,
    bool clearSelectedNotification = false,
    bool? isDetailLoading,
    String? detailError,
    bool clearDetailError = false,
    bool? unreadOnly,
    int? currentPage,
    int? lastPage,
    int? total,
    int? unreadCount,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return NotificationState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      notifications: notifications ?? this.notifications,
      selectedNotification: clearSelectedNotification
          ? null
          : (selectedNotification ?? this.selectedNotification),
      isDetailLoading: isDetailLoading ?? this.isDetailLoading,
      detailError: clearDetailError ? null : (detailError ?? this.detailError),
      unreadOnly: unreadOnly ?? this.unreadOnly,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      unreadCount: unreadCount ?? this.unreadCount,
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
        notifications,
        selectedNotification,
        isDetailLoading,
        detailError,
        unreadOnly,
        currentPage,
        lastPage,
        total,
        unreadCount,
        errorMessage,
        actionMessage,
      ];
}

// ==================== BLOC ====================

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotificationsUseCase getNotificationsUseCase;
  final GetNotificationByIdUseCase getNotificationByIdUseCase;
  final MarkNotificationReadUseCase markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase markAllNotificationsReadUseCase;

  NotificationBloc({
    required this.getNotificationsUseCase,
    required this.getNotificationByIdUseCase,
    required this.markNotificationReadUseCase,
    required this.markAllNotificationsReadUseCase,
  }) : super(const NotificationState()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
    on<LoadMoreNotificationsEvent>(_onLoadMore);
    on<FilterNotificationsEvent>(_onFilterNotifications);
    on<LoadNotificationDetailsEvent>(_onLoadNotificationDetails);
    on<MarkNotificationReadEvent>(_onMarkNotificationRead);
    on<MarkAllNotificationsReadEvent>(_onMarkAllNotificationsRead);
  }

  Future<void> _onLoadNotifications(
    LoadNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final targetUnreadOnly = event.unreadOnly ?? state.unreadOnly;
      final filterChanged = targetUnreadOnly != state.unreadOnly;

      if (!event.refresh || state.notifications.isEmpty || filterChanged) {
        emit(
          state.copyWith(
            status: NotificationViewStatus.loading,
            unreadOnly: targetUnreadOnly,
            clearErrorMessage: true,
          ),
        );
      }

      final res = await getNotificationsUseCase(
        unreadOnly: targetUnreadOnly,
        page: 1,
      );

      if (res.failure != null) {
        if (event.refresh && state.notifications.isNotEmpty && !filterChanged) {
          emit(
            state.copyWith(
              actionStatus: NotificationActionStatus.failure,
              actionType: NotificationActionType.none,
              actionMessage: res.failure!.message,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: NotificationViewStatus.error,
              errorMessage: res.failure!.message,
            ),
          );
        }
        return;
      }

      emit(
        state.copyWith(
          status: NotificationViewStatus.loaded,
          notifications: res.notifications,
          unreadOnly: targetUnreadOnly,
          currentPage: res.currentPage,
          lastPage: res.lastPage,
          total: res.total,
          unreadCount: res.unreadCount,
          clearErrorMessage: true,
        ),
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onLoadMore(
    LoadMoreNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    if (!state.hasMore ||
        state.status == NotificationViewStatus.loadingMore ||
        state.status == NotificationViewStatus.loading) {
      return;
    }

    emit(
      state.copyWith(
        status: NotificationViewStatus.loadingMore,
        actionStatus: NotificationActionStatus.idle,
        clearActionMessage: true,
      ),
    );

    final nextPage = state.currentPage + 1;
    final res = await getNotificationsUseCase(
      unreadOnly: state.unreadOnly,
      page: nextPage,
    );

    if (res.failure != null) {
      emit(
        state.copyWith(
          status: NotificationViewStatus.loaded,
          actionStatus: NotificationActionStatus.failure,
          actionType: NotificationActionType.none,
          actionMessage: res.failure!.message,
        ),
      );
      return;
    }

    final merged = List<NotificationItemEntity>.from(state.notifications);
    for (final item in res.notifications) {
      final idx = merged.indexWhere((e) => e.id == item.id);
      if (idx == -1) {
        merged.add(item);
      } else {
        merged[idx] = item;
      }
    }

    emit(
      state.copyWith(
        status: NotificationViewStatus.loaded,
        notifications: merged,
        currentPage: res.currentPage,
        lastPage: res.lastPage,
        total: res.total,
        unreadCount: res.unreadCount,
      ),
    );
  }

  Future<void> _onFilterNotifications(
    FilterNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    add(LoadNotificationsEvent(unreadOnly: event.unreadOnly));
  }

  Future<void> _onLoadNotificationDetails(
    LoadNotificationDetailsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isDetailLoading: true,
          clearDetailError: true,
        ),
      );

      final res = await getNotificationByIdUseCase(event.id);
      if (res.failure != null || res.notification == null) {
        emit(
          state.copyWith(
            isDetailLoading: false,
            detailError:
                res.failure?.message ?? 'Failed to load notification details.',
          ),
        );
        return;
      }

      final fetched = res.notification!;
      bool wasPreviouslyUnread = false;
      final updatedList = state.notifications.map((item) {
        if (item.id == fetched.id) {
          wasPreviouslyUnread = !item.isRead;
          return fetched;
        }
        return item;
      }).toList();

      final nextUnreadCount = (wasPreviouslyUnread &&
              fetched.isRead &&
              state.unreadCount > 0)
          ? state.unreadCount - 1
          : state.unreadCount;

      emit(
        state.copyWith(
          isDetailLoading: false,
          selectedNotification: fetched,
          notifications: updatedList,
          unreadCount: nextUnreadCount,
          clearDetailError: true,
        ),
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onMarkNotificationRead(
    MarkNotificationReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(
      state.copyWith(
        actionStatus: NotificationActionStatus.submitting,
        actionType: NotificationActionType.markRead,
        clearActionMessage: true,
      ),
    );

    final res = await markNotificationReadUseCase(event.id);
    if (res.failure != null) {
      emit(
        state.copyWith(
          actionStatus: NotificationActionStatus.failure,
          actionType: NotificationActionType.markRead,
          actionMessage: res.failure!.message,
        ),
      );
      return;
    }

    bool wasUnread = false;
    for (final item in state.notifications) {
      if (item.id == event.id && !item.isRead) {
        wasUnread = true;
        break;
      }
    }
    if (!wasUnread &&
        state.selectedNotification?.id == event.id &&
        !(state.selectedNotification?.isRead ?? true)) {
      wasUnread = true;
    }

    final now = DateTime.now();
    final updatedFromServer = res.notification;
    final List<NotificationItemEntity> updatedList = [];
    for (final item in state.notifications) {
      if (item.id == event.id) {
        final nextItem = updatedFromServer ??
            item.copyWith(
              isRead: true,
              readAt: item.readAt ?? now,
            );
        if (!state.unreadOnly) {
          updatedList.add(nextItem);
        }
      } else {
        updatedList.add(item);
      }
    }

    NotificationItemEntity? nextSelected = state.selectedNotification;
    if (nextSelected != null && nextSelected.id == event.id) {
      nextSelected = updatedFromServer ??
          nextSelected.copyWith(
            isRead: true,
            readAt: nextSelected.readAt ?? now,
          );
    }

    final nextUnreadCount =
        (wasUnread && state.unreadCount > 0) ? state.unreadCount - 1 : state.unreadCount;
    final nextTotal =
        (state.unreadOnly && wasUnread && state.total > 0) ? state.total - 1 : state.total;

    emit(
      state.copyWith(
        actionStatus: NotificationActionStatus.success,
        actionType: NotificationActionType.markRead,
        notifications: updatedList,
        selectedNotification: nextSelected,
        total: nextTotal,
        unreadCount: nextUnreadCount,
        actionMessage: res.message ?? 'Notification marked as read.',
      ),
    );
  }

  Future<void> _onMarkAllNotificationsRead(
    MarkAllNotificationsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(
      state.copyWith(
        actionStatus: NotificationActionStatus.submitting,
        actionType: NotificationActionType.markAllRead,
        clearActionMessage: true,
      ),
    );

    final res = await markAllNotificationsReadUseCase();
    if (!res.success || res.failure != null) {
      emit(
        state.copyWith(
          actionStatus: NotificationActionStatus.failure,
          actionType: NotificationActionType.markAllRead,
          actionMessage:
              res.failure?.message ?? 'Failed to mark all notifications read.',
        ),
      );
      return;
    }

    final now = DateTime.now();
    final updatedList = state.unreadOnly
        ? <NotificationItemEntity>[]
        : state.notifications
            .map(
              (item) => item.isRead
                  ? item
                  : item.copyWith(isRead: true, readAt: item.readAt ?? now),
            )
            .toList();

    final nextSelected = state.selectedNotification?.copyWith(
      isRead: true,
      readAt: state.selectedNotification!.readAt ?? now,
    );

    emit(
      state.copyWith(
        actionStatus: NotificationActionStatus.success,
        actionType: NotificationActionType.markAllRead,
        notifications: updatedList,
        selectedNotification: nextSelected,
        currentPage: state.unreadOnly ? 1 : state.currentPage,
        lastPage: state.unreadOnly ? 1 : state.lastPage,
        total: state.unreadOnly ? 0 : state.total,
        unreadCount: 0,
        actionMessage: res.message ?? 'All notifications marked as read.',
      ),
    );
  }
}
