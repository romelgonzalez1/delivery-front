import 'package:flutter_bloc/flutter_bloc.dart';
// Importa el servicio desde la misma carpeta
import 'auth_service.dart';
// Importa el estado desde la misma carpeta
import 'auth_state.dart';
// Importa el storage desde la carpeta 'core'
import '../../common/SessionManager.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;
  final SessionManager _sessionManager;

  AuthCubit(this._authService, this._sessionManager) : super(AuthInitial()) {
    checkAuthStatus();
  }

  void checkAuthStatus() async {
    final token = await _sessionManager.getToken();
    if (token != null) {
      emit(Authenticated(token));
    } else {
      emit(Unauthenticated());
    }
  }

  void login(String email, String password) async {
    emit(AuthLoading());
    try {
      final token = await _authService.login(email, password);
      await _sessionManager.saveToken(token);
      emit(Authenticated(token));
    } catch (e) {
      emit(AuthFailure(e.toString()));
      await Future.delayed(const Duration(milliseconds: 100));
      emit(Unauthenticated());
    }
  }

  void logout() async {
    await _sessionManager.clearSession();
    emit(Unauthenticated());
  }
}
