import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../repositories/auth_repository.dart';
import '../../utils/validators.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    if (!Validators.isValidEmail(event.email)) {
      emit(const AuthError('Введите корректный email'));
      return;
    }

    if (!Validators.isValidPassword(event.password)) {
      emit(const AuthError('Пароль должен содержать минимум 6 символов'));
      return;
    }

    final success = await authRepository.login(event.email, event.password);

    if (success) {
      final user = authRepository.currentUser!;
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthError('Неверный email или пароль'));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    if (!Validators.isValidName(event.name)) {
      emit(const AuthError('Имя должно содержать минимум 2 символа'));
      return;
    }

    if (!Validators.isValidEmail(event.email)) {
      emit(const AuthError('Введите корректный email'));
      return;
    }

    if (!Validators.isValidPassword(event.password)) {
      emit(const AuthError('Пароль должен содержать минимум 6 символов'));
      return;
    }

    if (!Validators.doPasswordsMatch(event.password, event.confirmPassword)) {
      emit(const AuthError('Пароли не совпадают'));
      return;
    }

    final success = await authRepository.register(
      event.name,
      event.email,
      event.password,
    );

    if (success) {
      await authRepository.login(event.email, event.password);
      final user = authRepository.currentUser!;
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthError('Пользователь с таким email уже существует'));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    authRepository.logout();
    emit(AuthInitial());
  }
}