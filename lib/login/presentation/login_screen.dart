import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/auth_cubit.dart';
import '../services/auth_state.dart';

// Se convierte a StatefulWidget para manejar el estado de visibilidad de la contraseña
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores para obtener el texto de los campos
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  // Variable de estado para el icono del ojo
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Definimos los colores del diseño para usarlos fácilmente
    const primaryColor = Color(0xFFF97F29); // Naranja del diseño
    const cardBackgroundColor = Color(0xFFFDEB7A); // Amarillo del diseño

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // El ícono de la flecha de regreso
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black54),
          onPressed: () => Navigator.of(
            context,
          ).pop(), // Para que funcione si vienes de otra pantalla
        ),
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        // El LISTENER se usa para acciones que no reconstruyen la UI, como mostrar un error
        listener: (context, state) {
          if (state is AuthFailure) {
            // Si el estado es de falla, muestra una barra de error en la parte inferior
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        // El BUILDER se encarga de dibujar la UI según el estado actual
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          // El Stack nos permite poner un indicador de carga encima de la pantalla
          return Stack(
            children: [
              // El SingleChildScrollView permite hacer scroll si el teclado aparece
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    // 1. Logo de la empresa
                    Image.asset(
                      'assets/images/delivery_logo.jpg', // <-- ¡ASEGÚRATE DE QUE ESTE NOMBRE SEA CORRECTO!
                      height: 60,
                    ),
                    const SizedBox(height: 20),

                    // 2. Título "Iniciar Sesión"
                    const Text(
                      'Iniciar Sesión',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // 3. Contenedor amarillo del formulario
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: cardBackgroundColor,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Campo de Correo
                          const Text(
                            'CORREO',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _buildInputDecoration(
                              hint: 'example@gmail.com',
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Campo de Contraseña
                          const Text(
                            'CONTRASEÑA',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            decoration:
                                _buildInputDecoration(
                                  hint: '••••••••••',
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      // Cambia el estado para mostrar/ocultar la contraseña
                                      setState(() {
                                        _isPasswordVisible =
                                            !_isPasswordVisible;
                                      });
                                    },
                                  ),
                                ),
                          ),
                          const SizedBox(height: 30),

                          // Botón de Iniciar Sesión
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              minimumSize: const Size(double.infinity, 55),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 2,
                            ),
                            // Si está cargando, el botón se deshabilita (onPressed: null)
                            onPressed: isLoading
                                ? null
                                : () {
                                    // AQUÍ OCURRE LA MAGIA: Llamamos al Cubit con los datos de los campos
                                    context.read<AuthCubit>().login(
                                      _emailController.text.trim(),
                                      _passwordController.text.trim(),
                                    );
                                  },
                            child: const Text(
                              'INICIAR SESIÓN',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 40,
                    ), // Espacio al final para el scroll
                  ],
                ),
              ),

              // Si el estado es 'AuthLoading', muestra una capa semitransparente con un spinner
              if (isLoading)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: const Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // Pequeña función de ayuda para no repetir el estilo de los TextField
  InputDecoration _buildInputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none, // Sin borde
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    );
  }
}
