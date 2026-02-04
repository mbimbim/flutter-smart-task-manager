import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/constants.dart';
import '../../data/models/user_model.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final SharedPreferences sharedPreferences;

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.sharedPreferences,
  }) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<RegisterEvent>(_onRegister);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthEvent>(_onCheckAuth);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    final result = await loginUseCase(event.email, event.password);
    
    await result.fold<Future<void>>(
      (failure) async {
        emit(AuthError(failure.message));
      },
      (user) async {
        await _saveUserData(user.id, user.name, user.email, user.token ?? '');
        emit(AuthAuthenticated(user));
      },
    );
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    final result = await registerUseCase(event.name, event.email, event.password);
    
    await result.fold<Future<void>>(
      (failure) async {
        emit(AuthError(failure.message));
      },
      (user) async {
        await _saveUserData(user.id, user.name, user.email, user.token ?? '');
        emit(AuthAuthenticated(user));
      },
    );
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    final result = await logoutUseCase();
    
    await result.fold<Future<void>>(
      (failure) async {
        emit(AuthError(failure.message));
      },
      (_) async {
        await _clearUserData();
        emit(AuthUnauthenticated());
      },
    );
  }

  Future<void> _onCheckAuth(CheckAuthEvent event, Emitter<AuthState> emit) async {
    final token = sharedPreferences.getString(AppConstants.keyToken);
    
    if (token != null && token.isNotEmpty) {
      final userId = sharedPreferences.getInt(AppConstants.keyUserId) ?? 0;
      final userName = sharedPreferences.getString(AppConstants.keyUserName) ?? '';
      final userEmail = sharedPreferences.getString(AppConstants.keyUserEmail) ?? '';
      
      emit(AuthAuthenticated(
        UserModel(id: userId, name: userName, email: userEmail, token: token),
      ));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _saveUserData(int id, String name, String email, String token) async {
    await sharedPreferences.setInt(AppConstants.keyUserId, id);
    await sharedPreferences.setString(AppConstants.keyUserName, name);
    await sharedPreferences.setString(AppConstants.keyUserEmail, email);
    await sharedPreferences.setString(AppConstants.keyToken, token);
  }

  Future<void> _clearUserData() async {
    await sharedPreferences.remove(AppConstants.keyUserId);
    await sharedPreferences.remove(AppConstants.keyUserName);
    await sharedPreferences.remove(AppConstants.keyUserEmail);
    await sharedPreferences.remove(AppConstants.keyToken);
  }
}
