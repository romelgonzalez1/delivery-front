import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/store_model.dart';
import '../services/store_cubit.dart';
import '../services/store_state.dart';
import 'dart:async';
import '../../product/presentation/product_screen.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  // 2. Creamos el controller y el timer para el debounce
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel(); // Muy importante cancelar el timer
    super.dispose();
  }

  // 3. Creamos una función para manejar el cambio de texto
  void _onSearchChanged(String query) {
    // Si hay un timer activo, lo cancelamos
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    // Creamos un nuevo timer que esperará 1000ms antes de ejecutar la búsqueda
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      context.read<StoreCubit>().searchStores(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFF97F29);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.grey[100],
        elevation: 0,
        leading: const Icon(Icons.arrow_back_ios, color: Colors.black54),
        title: const Text(
          'Tiendas',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged, // <-- Aquí conectamos la función
              decoration: InputDecoration(
                hintText: 'Tiendas...',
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
            const SizedBox(height: 16),
            // Chips de Categorías
            _buildCategoryChips(),
            const SizedBox(height: 16),
            // Lista de Tiendas
            Expanded(
              child: BlocBuilder<StoreCubit, StoreState>(
                builder: (context, state) {
                  if (state is StoreLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: primaryColor),
                    );
                  }
                  if (state is StoreError) {
                    return Center(child: Text(state.message));
                  }
                  if (state is StoreLoaded) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.stores.length} Resultados',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: state.stores.length,
                            itemBuilder: (context, index) {
                              return _buildStoreCard(
                                context,
                                state.stores[index],
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      // Aquí iría tu BottomNavigationBar
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // Widgets de ayuda para mantener el código limpio

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Tiendas',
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
    );
  }

  Widget _buildCategoryChips() {
    final categories = ['Todos', 'Comida', 'Infantil', 'Complementos'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          bool isSelected = category == 'Todos';
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {},
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFFF97F29),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFFF97F29)
                      : Colors.grey[300]!,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStoreCard(BuildContext context, Store store) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      splashColor: const Color(0xFFF97F29).withOpacity(0.2),
      onTap: () {
        // Usamos el Navigator para empujar una nueva ruta (pantalla) a la pila.
        Navigator.push(
          context,
          MaterialPageRoute(
            // El builder crea la nueva pantalla a la que vamos a navegar.
            // Le pasamos el objeto 'store' completo al constructor de ProductScreen.
            builder: (context) => ProductScreen(store: store),
          ),
        );
      },

      // 3. El hijo del InkWell es el Card que ya tenías, para que se vea igual.
      child: Card(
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
                  store.image,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  // Maneja el error si una imagen no carga.
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[200],
                      child: Icon(Icons.storefront, color: Colors.grey[400]),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.description,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // El ícono de la flecha a la derecha.
              Container(
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFFF97F29),
                  size: 20,
                ),
                padding: const EdgeInsets.all(8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFFF97F29),
      unselectedItemColor: Colors.grey,
      currentIndex: 1, // 'Catálogo' está seleccionado
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Inicio',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Catálogo'),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart_outlined),
          label: 'Carrito',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Historial',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Perfil',
        ),
      ],
    );
  }
}
