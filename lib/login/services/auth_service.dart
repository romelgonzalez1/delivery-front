import 'package:dio/dio.dart';

class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  Future<String> login(String email, String password) async {
    try {
      final response = await _dio.post(
        'auth/login',
        data: {'email': email, 'password': password},
      );
      if (response.statusCode == 201 && response.data != null) {
        final token = response.data['token'];
        if (token != null) {
          return token;
        }
      }
      throw 'Token no encontrado en la respuesta.';
    } on DioException catch (e) {
      print(e);
      final errorMessage =
          e.response?.data['message'] ?? 'Error de red. Inténtalo de nuevo.';
      throw errorMessage;
    } catch (e) {
      throw 'Ocurrió un error inesperado.';
    }
  }
}
