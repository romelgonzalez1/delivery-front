import 'package:delivery_front/product/model/product_model.dart';
import 'package:delivery_front/product/services/product_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import './common/SessionManager.dart';
import 'package:dio/dio.dart';

// Importaciones de 'features'
import './login/services/auth_cubit.dart';
import './login/services/auth_service.dart';
import './login/services/auth_state.dart';
import './login/presentation/login_screen.dart';
// import 'features/login/login_screen.dart';

import './common/services/dio_cliente.dart';

import './store/services/store_service.dart';
import './store/services/store_cubit.dart';
import './store/presentation/store_screen.dart';

import './product/services/product_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiRepositoryProvider para los servicios
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => SessionManager()),
        RepositoryProvider<Dio>(create: (context) => createDioClient()),
        // El AuthService se inyecta de la misma manera
        RepositoryProvider<AuthService>(
          create: (context) => AuthService(
            context.read<Dio>(), // ¡Aquí ocurre la inyección!
          ),
        ),
        RepositoryProvider<StoreService>(
          create: (context) => StoreService(context.read<Dio>()),
        ),
        RepositoryProvider<ProductService>(
          create: (context) => ProductService(context.read<Dio>()),
        ),
      ],
      // BlocProvider para nuestro Cubit
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthCubit(
              context.read<AuthService>(),
              context.read<SessionManager>(),
            ),
          ),
          BlocProvider(
            create: (context) => StoreCubit(
              context.read<StoreService>(),
            )..fetchStores(), // '..' lo crea y llama a fetchStores() inmediatamente
          ),
        ],
        child: MaterialApp(title: 'Auth App', home: AuthWrapper()),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          return const StoreScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
