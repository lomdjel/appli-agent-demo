import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthUpdateProfileRequested>(_onUpdateProfileRequested);
    on<AuthForgotPasswordRequested>(_onForgotPasswordRequested);
    on<AuthResetPasswordRequested>(_onResetPasswordRequested);
    on<AuthResendVerificationRequested>(_onResendVerificationRequested);
  }

  Future<void> _onAuthCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await authRepository.getCurrentUser();
      final token = await authRepository.getStoredToken();
      if (user != null && token != null) {
        emit(AuthAuthenticated(user: user, accessToken: token));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onAuthLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await authRepository.login(event.email, event.password);
      emit(AuthAuthenticated(user: result.user, accessToken: result.accessToken));
    } catch (e) {
      emit(AuthError(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onAuthRegisterRequested(AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await authRepository.register(
        nom: event.nom,
        prenom: event.prenom,
        email: event.email,
        password: event.password,
        profileType: event.profileType,
        civility: event.civility,
        telephone: event.telephone,
        nationality: event.nationality,
      );
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      if (message == 'VERIFICATION_REQUIRED') {
        emit(AuthRegistrationSuccess());
      } else {
        emit(AuthError(message: message));
      }
    }
  }

  Future<void> _onAuthLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await authRepository.logout();
    emit(AuthUnauthenticated());
  }

  Future<void> _onForgotPasswordRequested(AuthForgotPasswordRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await authRepository.forgotPassword(event.email);
      emit(AuthPasswordResetSent());
    } catch (e) {
      emit(AuthError(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onResetPasswordRequested(AuthResetPasswordRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await authRepository.resetPassword(event.token, event.password);
      emit(AuthPasswordResetSuccess());
    } catch (e) {
      emit(AuthError(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onResendVerificationRequested(AuthResendVerificationRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await authRepository.resendVerificationEmail(event.email);
      emit(AuthVerificationEmailSent());
    } catch (e) {
      emit(AuthError(message: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> _onUpdateProfileRequested(AuthUpdateProfileRequested event, Emitter<AuthState> emit) async {
    final currentState = state;
    if (currentState is! AuthAuthenticated) return;

    // Don't emit AuthLoading here — it would trigger router redirect to /login
    try {
      final user = await authRepository.updateProfile(
        nom: event.nom,
        prenom: event.prenom,
        profileType: event.profileType,
        civility: event.civility,
        telephone: event.telephone,
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(AuthProfileUpdated(user: user, accessToken: currentState.accessToken));
    } catch (e) {
      emit(AuthError(message: e.toString().replaceFirst('Exception: ', '')));
      // Restore previous state after error
      emit(currentState);
    }
  }
}
