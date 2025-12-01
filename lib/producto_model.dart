import 'package:cloud_firestore/cloud_firestore.dart';

class ProductoModel {
  final String id;
  final String nombre;
  final String descripcion;
  final String categoria;
  final double precio;
  final String imagenUrl;
  final bool activo;

  ProductoModel({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.precio,
    required this.imagenUrl,
    required this.activo,
  });

  factory ProductoModel.desdeFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ProductoModel(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'] ?? '',
      categoria: data['categoria'] ?? '',
      precio: (data['precio'] ?? 0).toDouble(),
      imagenUrl: data['imagenUrl'] ?? '',
      activo: data['activo'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'precio': precio,
      'imagenUrl': imagenUrl,
      'activo': activo,
    };
  }
}
