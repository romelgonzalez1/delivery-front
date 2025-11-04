// lib/features/products/data/repositories/product_repository.dart
import 'package:dio/dio.dart';
import '../model/product_model.dart';

class ProductService {
  final Dio _dio;
  ProductService(this._dio);

  Future<List<Product>> getProductsByStore(
    String storeId, {
    int page = 1,
    int limit = 10,
    String? query,
    bool? inStock,
  }) async {
    try {
      final params = <String, dynamic>{'page': page, 'limit': limit};

      if (query != null && query.isNotEmpty) {
        params['q'] = query;
      }

      if (inStock != null && inStock) {
        params['inStock'] = inStock;
      }

      final response = await _dio.get(
        '/stores/$storeId/products',
        queryParameters: params,
      );

      if (response.statusCode == 200 || response.statusCode == 304) {
        final List<dynamic> productListJson =
            response.data['productDetails'] ?? response.data;
        if (productListJson.isEmpty) {
          return [];
        }
        return productListJson.map((json) => Product.fromJson(json)).toList();
      } else {
        throw 'No se pudieron cargar los productos.';
      }
    } on DioException catch (e) {
      final errorMessage = e.response?.data?['message'] ?? 'Error de red.';
      throw errorMessage;
    } catch (e) {
      print(e);
      throw 'Ocurrió un error inesperado.';
    }
  }
}
