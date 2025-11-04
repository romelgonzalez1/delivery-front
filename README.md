# Delivery - App Móvil (Flutter)

Bienvenido al repositorio de la aplicación móvil de Delivery. Esta es la aplicación cliente (front-end) construida con **Flutter**, diseñada para interactuar con la [API de Delivery](https://github.com/romelgonzalez1/delivery_api).

La aplicación permite a los usuarios autenticarse, explorar tiendas, buscar productos dentro de una tienda y ver los detalles de cada producto.

## Tabla de Contenidos

1.  [Stack Tecnológico (Front-End)](#stack-tecnológico-front-end)
2.  [Prerrequisitos](#prerrequisitos)
3.  [Instalación y Configuración](#instalación-y-configuración)
4.  [Ejecutando la Aplicación](#ejecutando-la-aplicación)
5.  [Proceso de Build para Producción](#proceso-de-build-para-producción)
6.  [Estructura del Proyecto](#estructura-del-proyecto)
7.  [Gestión de Estado (Cubit)](#gestión-de-estado-cubit)
8.  [Dependencia de la API](#dependencia-de-la-api)
9.  [Contacto](#contacto)

## Stack Tecnológico (Front-End)

-   **Framework**: [Flutter](https://flutter.dev/) (Versión 3.x recomendada)
-   **Lenguaje**: [Dart](https://dart.dev/)
-   **Gestión de Estado**: [flutter_bloc (Cubit)](https://bloclibrary.dev/)
-   **Peticiones HTTP**: [Dio](https://pub.dev/packages/dio)
-   **Almacenamiento Seguro**: [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
-   **Comparación de Objetos**: [Equatable](https://pub.dev/packages/equatable)

## Prerrequisitos

Antes de comenzar, asegúrate de tener instalado lo siguiente en tu entorno de desarrollo:

-   [**Flutter SDK**](https://docs.flutter.dev/get-started/install) (se recomienda el canal `stable`)
-   Un IDE configurado para Flutter, como [**Visual Studio Code**](https://code.visualstudio.com/) o [**Android Studio**](https://developer.android.com/studio).
-   Un emulador de Android, un simulador de iOS, o un dispositivo físico conectado.

## Instalación y Configuración

Sigue estos pasos para tener un entorno de desarrollo funcional.

### 1. Clonar el Repositorio

```bash
$ git clone <URL_DE_TU_REPOSITORIO_FRONTEND>
$ cd delivery_front
```

### 2. Instalar Dependencias

Flutter usa el gestor de paquetes `pub`. Este comando descargará todas las dependencias definidas en el archivo `pubspec.yaml`.

```bash
$ flutter pub get
```

### 3. Configurar la URL de la API

La aplicación necesita saber dónde se encuentra la API de backend para poder hacerle peticiones. Esta configuración está centralizada.

Abre el archivo `lib/core/dio_client.dart` y modifica la variable `baseUrl` con la dirección de tu API.

```dart
// lib/core/dio_client.dart

Dio createDioClient() {
  final options = BaseOptions(
    // ¡CAMBIA ESTA LÍNEA!
    baseUrl: 'http://localhost:3000/api', // O la URL de tu API desplegada

    // ...
  );
  // ...
}
```

¡Listo! Tu entorno de desarrollo está configurado.

## Ejecutando la Aplicación

### Modo Debug

Este comando compila y ejecuta la aplicación en modo de depuración en el dispositivo que tengas conectado o el emulador que tengas abierto. Incluye funcionalidades muy útiles como el **Hot Reload**.

```bash
$ flutter run
```

### Seleccionar un Dispositivo

Si tienes múltiples dispositivos/emuladores, puedes ver una lista con:
```bash
$ flutter devices
```
Y ejecutar en un dispositivo específico con:
```bash
$ flutter run -d <ID_DEL_DISPOSITIVO>
```

## Proceso de Build para Producción

Para generar los archivos de instalación de tu aplicación para las tiendas (Play Store, App Store).

### Android (APK o AppBundle)

Para generar un APK de release:
```bash
$ flutter build apk --release
```
Para generar un AppBundle (recomendado para la Play Store):
```bash
$ flutter build appbundle --release
```
Los archivos se encontrarán en la carpeta `build/app/outputs/`.

### iOS

```bash
$ flutter build ios --release```
Este comando genera un archivo `.app` en la carpeta `build/ios/`. Para la distribución en la App Store, se recomienda abrir el proyecto de Xcode (`ios/Runner.xcworkspace`) y seguir el proceso de archivado y subida desde allí.

## Estructura del Proyecto

La aplicación sigue una arquitectura por features para mantener el código organizado y escalable. La lógica principal se encuentra en la carpeta `lib/`.

```
lib/
├── core/               # Servicios y utilidades globales (cliente Dio, storage seguro).
│
└── features/           # Cada subcarpeta es una "característica" de la app.
    │
    ├── auth/           # Lógica de autenticación (Cubit, Service, State, Model).
    │
    ├── login/          # UI de la pantalla de Login.
    │
    ├── home/           # Lógica y UI para la lista de Tiendas.
    │
    └── products/       # Lógica y UI para la lista de Productos de una tienda.```

## Gestión de Estado (Cubit)

La aplicación utiliza el patrón BLoC (a través de su implementación más ligera, **Cubit**) para gestionar el estado de la UI. El flujo de datos es unidireccional y sigue este patrón:

1.  **UI (`Screen`)**: Un evento del usuario (ej. un clic) llama a una función en el Cubit.
2.  **Cubit**: Recibe la orden, emite un estado de `Loading`, y llama al Repositorio/Servicio correspondiente.
3.  **Repositorio/Servicio**: Se encarga de la lógica de datos (ej. hacer la petición HTTP a la API).
4.  **Cubit**: Recibe los datos (o el error) del Repositorio y emite un nuevo estado (`Loaded` o `Error`).
5.  **UI (`Screen`)**: El widget `BlocBuilder` escucha el nuevo estado y se reconstruye para mostrar la información actualizada.

## Dependencia de la API

Esta aplicación es un **cliente** y no funcionará sin la API de backend. Asegúrate de tener la [API de Delivery](https://github.com/romelgonzalez1/delivery_api) corriendo y accesible en la URL que configuraste en el paso 3 de la instalación.

## Contacto

Este proyecto es mantenido por **Romel Gonzalez**.

-   **Correo**: [romel.gonzalez0036@gmail.com](mailto:romel.gonzalez0036@gmail.com)
-   **LinkedIn**: [Romel Gonzalez](https://www.linkedin.com/in/romel-gonzalez-37a88b2a6)