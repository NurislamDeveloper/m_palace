import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

// Events
abstract class AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  AuthLoginRequested(this.email, this.password);
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  AuthRegisterRequested(this.name, this.email, this.password);
}

class AuthLogoutRequested extends AuthEvent {}

class AuthCheckRequested extends AuthEvent {}

class AuthPasswordChangeRequested extends AuthEvent {
  final int userId;
  final String currentPassword;
  final String newPassword;
  AuthPasswordChangeRequested(this.userId, this.currentPassword, this.newPassword);
}

class AuthAccountDeleteRequested extends AuthEvent {
  final int userId;
  AuthAccountDeleteRequested(this.userId);
}

// States
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;
  AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthPasswordChanged extends AuthState {}

class AuthAccountDeleted extends AuthState {}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthPasswordChangeRequested>(_onPasswordChangeRequested);
    on<AuthAccountDeleteRequested>(_onAccountDeleteRequested);
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('AuthBloc: _onLoginRequested called with email: ${event.email}');
    emit(AuthLoading());
    try {
      final user = await _authRepository.login(event.email, event.password);
      if (user != null) {
        print('AuthBloc: Login successful, user: $user');
        emit(AuthAuthenticated(user));
      } else {
        print('AuthBloc: Login failed - invalid credentials');
        emit(AuthError('Invalid credentials'));
      }
    } catch (e) {
      print('AuthBloc: Login error: $e');
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('AuthBloc: _onRegisterRequested called with name: ${event.name}, email: ${event.email}');
    emit(AuthLoading());
    try {
      final user = await _authRepository.register(
        event.name,
        event.email,
        event.password,
      );
      print('AuthBloc: Registration successful, user: $user');
      emit(AuthAuthenticated(user));
    } catch (e) {
      print('AuthBloc: Registration error: $e');
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.logout();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onPasswordChangeRequested(
    AuthPasswordChangeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.changePassword(
        event.userId,
        event.currentPassword,
        event.newPassword,
      );
      emit(AuthPasswordChanged());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onAccountDeleteRequested(
    AuthAccountDeleteRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.deleteAccount(event.userId);
      emit(AuthAccountDeleted());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}

