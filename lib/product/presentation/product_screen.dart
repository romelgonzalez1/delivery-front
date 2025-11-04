import 'dart:async'; // Para el Timer
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import '../../store/model/store_model.dart';
import '../model/product_model.dart';
import '../services/product_service.dart';
import '../services/product_cubit.dart';
import '../services/product_state.dart';
import './product_detail_sheet.dart';

// El widget principal no cambia, sigue configurando los providers
class ProductScreen extends StatelessWidget {
  final Store store;
  const ProductScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => ProductService(context.read<Dio>()),
      child: BlocProvider(
        create: (context) =>
            ProductCubit(context.read<ProductService>())
              ..fetchProducts(store.id),
        child: ProductView(store: store),
      ),
    );
  }
}

// --- ✨ AQUÍ ESTÁN TODOS LOS CAMBIOS IMPORTANTES ✨ ---

// 1. Convertimos ProductView a un StatefulWidget
class ProductView extends StatefulWidget {
  final Store store;
  const ProductView({super.key, required this.store});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  bool _inStockOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _triggerSearch() {
    // Leemos los valores actuales del buscador y del switch
    final query = _searchController.text.trim();
    final inStock = _inStockOnly;

    // Y se los pasamos al cubit
    context.read<ProductCubit>().searchProducts(
      widget.store.id,
      query,
      inStock: inStock,
    );
  }

  // 3. Adaptamos la función de búsqueda para que use el ProductCubit
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _triggerSearch();
    });
  }

  void _showProductDetails(BuildContext context, Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que el contenido determine la altura
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        // Usamos un widget separado y con estado para el contenido del modal
        return ProductDetailSheet(product: product);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFF97F29);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.grey[100],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black54),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.store.name,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        // 4. Usamos un Column para añadir el buscador encima de la lista
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged, // Conectamos la función
              decoration: InputDecoration(
                hintText: 'Buscar productos en ${widget.store.name}...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Mostrar sólo en stock",
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: _inStockOnly,
                    activeColor: const Color(0xFFF97F29),
                    onChanged: (newValue) {
                      // Primero, actualizamos el estado de la UI para que el switch se mueva
                      setState(() {
                        _inStockOnly = newValue;
                      });
                      // Luego, disparamos una nueva búsqueda con el nuevo valor del filtro
                      _triggerSearch();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 5. La lista ahora está dentro de un Expanded para que ocupe el resto del espacio
            Expanded(
              child: BlocBuilder<ProductCubit, ProductState>(
                builder: (context, state) {
                  if (state is ProductLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: primaryColor),
                    );
                  }
                  if (state is ProductError) {
                    return Center(child: Text(state.message));
                  }
                  if (state is ProductLoaded) {
                    if (state.products.isEmpty) {
                      return const Center(
                        child: Text("No se encontraron productos."),
                      );
                    }
                    return ListView.builder(
                      itemCount: state.products.length,
                      itemBuilder: (context, index) {
                        final product = state.products[index];
                        return InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: () {
                            _showProductDetails(context, product);
                          },
                          child: _buildProductCard(product),
                        );

                        // return _buildProductCard(state.products[index]);
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                product.image,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.shopping_bag_outlined,
                  size: 60,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${product.price.toStringAsFixed(2)}\$',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.amber[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: Color(0xFFF97F29)),
                  padding: const EdgeInsets.all(4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
