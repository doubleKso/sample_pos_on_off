import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthStatus {
  initial,
  unauthenticated,
  authenticating,
  authenticated,
  failure,
}

class AuthState extends Equatable {
  const AuthState({
    required this.status,
    required this.email,
    required this.errorMessage,
  });

  const AuthState.initial()
    : status = AuthStatus.initial,
      email = null,
      errorMessage = null;

  final AuthStatus status;
  final String? email;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    String? email,
    String? errorMessage,
    bool clearEmail = false,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      email: clearEmail ? null : email ?? this.email,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, email, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required SharedPreferences sharedPreferences})
    : _sharedPreferences = sharedPreferences,
      super(const AuthState.initial());

  static const String _sessionEmailKey = 'auth.session.email';

  final SharedPreferences _sharedPreferences;

  Future<void> restoreSession() async {
    final email = _sharedPreferences.getString(_sessionEmailKey);
    if (email == null || email.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearEmail: true,
          clearError: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        email: email,
        clearError: true,
      ),
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    final normalizedEmail = email.trim().toLowerCase();

    emit(state.copyWith(status: AuthStatus.authenticating, clearError: true));

    await Future<void>.delayed(const Duration(milliseconds: 450));

    final hasEmail =
        normalizedEmail.contains('@') &&
        normalizedEmail.contains('.') &&
        normalizedEmail.length >= 6;
    final hasPassword = password.length >= 6;

    if (!hasEmail || !hasPassword) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage:
              'Login failed. Use a valid email and password with at least 6 characters.',
          clearEmail: true,
        ),
      );
      return;
    }

    await _sharedPreferences.setString(_sessionEmailKey, normalizedEmail);

    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        email: normalizedEmail,
        clearError: true,
      ),
    );
  }

  Future<void> signOut() async {
    await _sharedPreferences.remove(_sessionEmailKey);
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearEmail: true,
        clearError: true,
      ),
    );
  }
}
