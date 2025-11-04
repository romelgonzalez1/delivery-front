import 'package:dio/dio.dart';
import '../model/store_model.dart';

class StoreService {
  final Dio _dio;
  StoreService(this._dio);

  Future<List<Store>> getStores({
    int page = 1,
    int limit = 10,
    String? query,
  }) async {
    try {
      final params = <String, dynamic>{'page': page, 'limit': limit};

      if (query != null && query.isNotEmpty) {
        params['q'] = query;
      }

      final response = await _dio.get('stores', queryParameters: params);

      if (response.statusCode == 200 && response.data != null) {
        // Asumimos que la API devuelve una lista de objetos
        final List<dynamic> storeListJson =
            response.data['stores'] ?? response.data;
        return storeListJson.map((json) => Store.fromJson(json)).toList();
      } else {
        throw 'No se pudieron cargar las tiendas.';
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data['message'] ?? 'Error de red. Inténtalo de nuevo.';
      throw errorMessage;
    } catch (e) {
      print(e);
      throw 'Ocurrió un error inesperado.';
    }
  }
}
