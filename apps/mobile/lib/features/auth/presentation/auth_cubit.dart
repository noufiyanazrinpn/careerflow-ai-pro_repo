import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  failure,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  final AuthStatus status;
  final Map<String, dynamic>? user;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    Map<String, dynamic>? user,
    String? errorMessage,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : user ?? this.user,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(
      status: AuthStatus.loading,
      clearError: true,
    ));

    try {
      final result = await _repository.login(
        email: email,
        password: password,
      );

      final user = Map<String, dynamic>.from(result['user']);

      emit(AuthState(
        status: AuthStatus.authenticated,
        user: user,
      ));
    } catch (error) {
      emit(AuthState(
        status: AuthStatus.failure,
        errorMessage: _message(error),
      ));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(
      status: AuthStatus.loading,
      clearError: true,
    ));

    try {
      final result = await _repository.register(
        name: name,
        email: email,
        password: password,
      );

      final user = Map<String, dynamic>.from(result['user']);

      emit(AuthState(
        status: AuthStatus.authenticated,
        user: user,
      ));
    } catch (error) {
      emit(AuthState(
        status: AuthStatus.failure,
        errorMessage: _message(error),
      ));
    }
  }

  Future<void> restoreSession() async {
    emit(state.copyWith(
      status: AuthStatus.loading,
      clearError: true,
    ));

    try {
      final user = await _repository.getCurrentUser();

      emit(AuthState(
        status: AuthStatus.authenticated,
        user: user,
      ));
    } catch (_) {
      await _repository.logout();

      emit(const AuthState(
        status: AuthStatus.unauthenticated,
      ));
    }
  }

  Future<void> logout() async {
    await _repository.logout();

    emit(const AuthState(
      status: AuthStatus.unauthenticated,
    ));
  }

  String _message(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
