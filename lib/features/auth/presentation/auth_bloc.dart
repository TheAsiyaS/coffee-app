import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/app_exception.dart';
import '../domain/auth_repository.dart';

sealed class AuthEvent {
  const AuthEvent();
}

/// The app opened.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class SignInSubmitted extends AuthEvent {
  const SignInSubmitted(this.username, this.password);

  final String username;
  final String password;
}

final class SignUpSubmitted extends AuthEvent {
  const SignUpSubmitted(this.username, this.password);

  final String username;
  final String password;
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

final class AccountDeletionSubmitted extends AuthEvent {
  const AccountDeletionSubmitted(this.password);

  final String password;
}

enum AuthStatus { unknown, signedOut, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.username,
    this.isBusy = false,
    this.errorMessage,
  });

  const AuthState.signedOut() : this(status: AuthStatus.signedOut);

  const AuthState.signedIn(String username)
    : this(status: AuthStatus.signedIn, username: username);

  final AuthStatus status;
  final String? username;

  /// True while a form is being checked.
  final bool isBusy;
  final String? errorMessage;

  AuthState busy() =>
      AuthState(status: status, username: username, isBusy: true);

  AuthState failed(String message) =>
      AuthState(status: status, username: username, errorMessage: message);

  @override
  List<Object?> get props => [status, username, isBusy, errorMessage];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._auth) : super(const AuthState()) {
    // While one request runs, more taps on the button are ignored.
    on<AuthEvent>(_onEvent, transformer: droppable());
  }

  final AuthRepository _auth;

  Future<void> _onEvent(AuthEvent event, Emitter<AuthState> emit) async {
    final before = state;
    emit(before.busy());
    try {
      emit(await _next(event, before));
    } on Object catch (error, stackTrace) {
      if (error is! AppException) addError(error, stackTrace);
      emit(
        event is AuthStarted
            ? const AuthState.signedOut()
            : before.failed(AppException.messageFor(error)),
      );
    }
  }

  Future<AuthState> _next(AuthEvent event, AuthState before) async {
    switch (event) {
      case AuthStarted():
        final username = await _auth.currentUser();
        return username == null
            ? const AuthState.signedOut()
            : AuthState.signedIn(username);
      case SignInSubmitted(:final username, :final password):
        return AuthState.signedIn(
          await _auth.signIn(username: username, password: password),
        );
      case SignUpSubmitted(:final username, :final password):
        return AuthState.signedIn(
          await _auth.signUp(username: username, password: password),
        );
      case SignOutRequested():
        await _auth.signOut();
        return const AuthState.signedOut();
      case AccountDeletionSubmitted(:final password):
        final username = before.username;
        if (username == null) return const AuthState.signedOut();
        await _auth.deleteAccount(username: username, password: password);
        return const AuthState.signedOut();
    }
  }
}
