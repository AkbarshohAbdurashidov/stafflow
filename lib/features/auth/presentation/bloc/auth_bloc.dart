import 'dart:developer' as developer;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/auth_repository.dart';

abstract class AuthEvent {}

class AuthCheckStarted extends AuthEvent {}

class AuthLoginSubmitted extends AuthEvent {
  final String identifier;
  final String password;

  AuthLoginSubmitted({required this.identifier, required this.password});
}

class AuthOtpSubmitted extends AuthEvent {
  final String tempAuthToken;
  final String otp;

  AuthOtpSubmitted({required this.tempAuthToken, required this.otp});
}

class AuthLogoutRequested extends AuthEvent {}

class AuthProfileUpdateRequested extends AuthEvent {
  final String? name;
  final String? email;
  final String? phone;

  AuthProfileUpdateRequested({this.name, this.email, this.phone});
}

class AuthErrorCleared extends AuthEvent {}

class AuthOtpErrorCleared extends AuthEvent {}

enum LoginResult { success, otpRequired, error }

const _absent = Object();

class AuthState {
  final Employee? currentUser;
  final bool isInitializing;
  final bool isLoading;
  final String? errorMessage;
  final bool isOtpLoading;
  final String? otpError;
  final String? tempAuthToken;
  final LoginResult? loginResult;

  const AuthState({
    this.currentUser,
    this.isInitializing = false,
    this.isLoading = false,
    this.errorMessage,
    this.isOtpLoading = false,
    this.otpError,
    this.tempAuthToken,
    this.loginResult,
  });

  bool get isAuthenticated => currentUser != null;

  static const initial = AuthState(isInitializing: true);

  AuthState copyWith({
    Object? currentUser = _absent,
    bool? isInitializing,
    bool? isLoading,
    Object? errorMessage = _absent,
    bool? isOtpLoading,
    Object? otpError = _absent,
    Object? tempAuthToken = _absent,
    Object? loginResult = _absent,
  }) {
    return AuthState(
      currentUser: currentUser == _absent
          ? this.currentUser
          : currentUser as Employee?,
      isInitializing: isInitializing ?? this.isInitializing,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage == _absent
          ? this.errorMessage
          : errorMessage as String?,
      isOtpLoading: isOtpLoading ?? this.isOtpLoading,
      otpError: otpError == _absent ? this.otpError : otpError as String?,
      tempAuthToken: tempAuthToken == _absent
          ? this.tempAuthToken
          : tempAuthToken as String?,
      loginResult: loginResult == _absent
          ? this.loginResult
          : loginResult as LoginResult?,
    );
  }
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc({required this.repository}) : super(AuthState.initial) {
    on<AuthCheckStarted>(_onCheckStarted);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthOtpSubmitted>(_onOtpSubmitted);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthProfileUpdateRequested>(_onProfileUpdateRequested);
    on<AuthErrorCleared>(_onErrorCleared);
    on<AuthOtpErrorCleared>(_onOtpErrorCleared);
  }

  Future<void> _onCheckStarted(
    AuthCheckStarted event,
    Emitter<AuthState> emit,
  ) async {
    developer.log('checkAuth boshlandi', name: 'AUTH_BLOC');
    emit(state.copyWith(isInitializing: true));

    try {
      await Future.delayed(const Duration(seconds: 2));
      final user = await repository.getCurrentUser();
      developer.log(
        'checkAuth: ${user != null ? "User topildi" : "topilmadi"}',
        name: 'AUTH_BLOC',
      );
      emit(state.copyWith(currentUser: user, isInitializing: false));
    } catch (e) {
      developer.log('checkAuth xatolik: $e', name: 'AUTH_BLOC');
      emit(state.copyWith(currentUser: null, isInitializing: false));
    }
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    developer.log('Login: ${event.identifier}', name: 'AUTH_BLOC');
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        loginResult: null,
        tempAuthToken: null,
      ),
    );

    try {
      final user = await repository.login(event.identifier, event.password);
      developer.log('Login muvaffaqiyatli: ${user.name}', name: 'AUTH_BLOC');
      emit(
        state.copyWith(
          currentUser: user,
          isLoading: false,
          loginResult: LoginResult.success,
        ),
      );
    } on OtpRequiredException catch (e) {
      developer.log('OTP talab qilinmoqda', name: 'AUTH_BLOC');
      emit(
        state.copyWith(
          isLoading: false,
          tempAuthToken: e.tempAuthToken,
          loginResult: LoginResult.otpRequired,
        ),
      );
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      developer.log('Login xatoligi: $msg', name: 'AUTH_BLOC');
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: msg,
          currentUser: null,
          loginResult: LoginResult.error,
        ),
      );
    }
  }

  Future<void> _onOtpSubmitted(
    AuthOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    developer.log('verifyOtp', name: 'AUTH_BLOC');
    emit(state.copyWith(isOtpLoading: true, otpError: null));

    try {
      final user = await repository.verifyOtp(event.tempAuthToken, event.otp);
      developer.log(
        'verifyOtp muvaffaqiyatli: ${user.name}',
        name: 'AUTH_BLOC',
      );
      emit(
        state.copyWith(
          currentUser: user,
          isOtpLoading: false,
          tempAuthToken: null,
        ),
      );
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      developer.log('verifyOtp xatoligi: $msg', name: 'AUTH_BLOC');
      emit(state.copyWith(isOtpLoading: false, otpError: msg));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    developer.log('Logout', name: 'AUTH_BLOC');
    await repository.logout();
    emit(state.copyWith(currentUser: null));
  }

  Future<void> _onProfileUpdateRequested(
    AuthProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final user = await repository.updateProfile(
        name: event.name,
        email: event.email,
        phone: event.phone,
      );
      emit(state.copyWith(currentUser: user, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceAll('Exception: ', ''),
        ),
      );
    }
  }

  void _onErrorCleared(AuthErrorCleared event, Emitter<AuthState> emit) {
    emit(state.copyWith(errorMessage: null));
  }

  void _onOtpErrorCleared(AuthOtpErrorCleared event, Emitter<AuthState> emit) {
    emit(state.copyWith(otpError: null));
  }
}
