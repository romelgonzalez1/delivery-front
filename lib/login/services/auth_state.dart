import 'package:equatable/equatable.dart';

// 1. La clase "Plantilla" o "Contrato"
abstract class AuthState extends Equatable {
  const AuthState();

  // Esto es para que Equatable sepa qué propiedades comparar
  @override
  List<Object?> get props => [];
}

// 2. El estado cuando la app se inicia
class AuthInitial extends AuthState {}

// 3. El estado cuando el usuario NO está autenticado
class Unauthenticated extends AuthState {}

// 4. El estado cuando se está procesando el login
class AuthLoading extends AuthState {}

// 5. El estado de ÉXITO: el usuario está autenticado
class Authenticated extends AuthState {
  final String token;

  const Authenticated(this.token);

  // Le decimos a Equatable que compare objetos Authenticated por su token
  @override
  List<Object?> get props => [token];
}

// 6. El estado de ERROR: el login falló
class AuthFailure extends AuthState {
  final String error;

  const AuthFailure(this.error);

  // Le decimos a Equatable que compare objetos AuthFailure por su mensaje de error
  @override
  List<Object?> get props => [error];
}
