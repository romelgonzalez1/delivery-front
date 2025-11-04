// lib/features/products/presentation/cubit/product_cubit.dart
import 'package:delivery_front/product/services/product_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/product_model.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductService _productService;

  ProductCubit(this._productService) : super(ProductInitial());

  Future<void> fetchProducts(String storeId) async {
    emit(ProductLoading());
    try {
      final products = await _productService.getProductsByStore(storeId);
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> searchProducts(
    String storeId,
    String query, {
    bool inStock = false,
  }) async {
    emit(ProductLoading());
    try {
      final products = await _productService.getProductsByStore(
        storeId,
        query: query,
        inStock: inStock,
      );
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }
}
