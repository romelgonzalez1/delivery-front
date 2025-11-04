import 'package:dio/dio.dart';

Dio createDioClient() {
  final options = BaseOptions(
    // baseUrl: 'http://localhost:3000/',
    baseUrl: 'https://delivery-api-48ls.onrender.com/',
    // Otros ajustes útiles:
    connectTimeout: const Duration(seconds: 5), // 5 segundos
    receiveTimeout: const Duration(seconds: 3), // 3 segundos
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  );

  final dio = Dio(options);

  return dio;
}
