import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_exception.dart';
import 'data_state.dart';

/// An event for a bloc that keeps something for the signed-in user.
abstract class UserDataEvent {
  const UserDataEvent();
}

/// The user signed in, or out when [username] is null.
final class UserChanged extends UserDataEvent {
  const UserChanged(this.username);

  final String? username;
}

/// "Try again" after loading failed.
final class ReloadRequested extends UserDataEvent {
  const ReloadRequested();
}

class UserDataState<T> extends Equatable {
  const UserDataState({
    required this.data,
    this.status = LoadStatus.initial,
    this.errorMessage,
    this.actionError,
    this.actionErrorCount = 0,
  });

  final LoadStatus status;
  final T data;

  /// Why the data could not be loaded.
  final String? errorMessage;

  /// Why the last change failed. The count goes up each time, so the same
  /// message can be shown twice.
  final String? actionError;
  final int actionErrorCount;

  @override
  List<Object?> get props => [
    status,
    data,
    errorMessage,
    actionError,
    actionErrorCount,
  ];
}

/// Loads the user's data when they sign in, and again after every change.
///
/// Favourites, ratings, the cart and the diary all work this way, so each of
/// them only says how to [load] and how to [apply] an event. Events run one at
/// a time: two quick taps cannot overwrite each other.
abstract class UserDataBloc<T> extends Bloc<UserDataEvent, UserDataState<T>> {
  UserDataBloc(this._empty) : super(UserDataState(data: _empty)) {
    on<UserDataEvent>(_onEvent, transformer: sequential());
  }

  final T _empty;
  String? _username;

  Future<T> load(String username);

  Future<void> apply(String username, UserDataEvent event);

  Future<void> _onEvent(
    UserDataEvent event,
    Emitter<UserDataState<T>> emit,
  ) async {
    if (event is UserChanged) {
      _username = event.username;
      return _reload(emit);
    }
    if (event is ReloadRequested) return _reload(emit);
    final username = _username;
    if (username == null) return;
    try {
      await apply(username, event);
      emit(
        UserDataState(
          status: LoadStatus.success,
          data: await load(username),
          actionErrorCount: state.actionErrorCount,
        ),
      );
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        UserDataState(
          status: state.status,
          data: state.data,
          errorMessage: state.errorMessage,
          actionError: AppException.messageFor(error),
          actionErrorCount: state.actionErrorCount + 1,
        ),
      );
    }
  }

  Future<void> _reload(Emitter<UserDataState<T>> emit) async {
    final username = _username;
    final errors = state.actionErrorCount;
    if (username == null) {
      return emit(UserDataState(data: _empty, actionErrorCount: errors));
    }
    emit(
      UserDataState(
        status: LoadStatus.loading,
        data: _empty,
        actionErrorCount: errors,
      ),
    );
    try {
      emit(
        UserDataState(
          status: LoadStatus.success,
          data: await load(username),
          actionErrorCount: errors,
        ),
      );
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        UserDataState(
          status: LoadStatus.failure,
          data: _empty,
          errorMessage: AppException.messageFor(error),
          actionErrorCount: errors,
        ),
      );
    }
  }
}
