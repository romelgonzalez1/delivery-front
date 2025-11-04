import 'package:equatable/equatable.dart';

class Store extends Equatable {
  final String id;
  final String name;
  final String description;
  final String image;

  const Store({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
  });

  // Fábrica para crear un objeto Store desde un mapa JSON
  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Nombre no disponible',
      description: json['description'] ?? 'Descripción no disponible',
      image:
          json['image'] ??
          'https://via.placeholder.com/150', // Una imagen por defecto
    );
  }

  @override
  List<Object?> get props => [id, name, description, image];
}
