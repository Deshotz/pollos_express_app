import 'package:cloud_firestore/cloud_firestore.dart';
import 'producto_model.dart';

class ProductosServicio {
  final CollectionReference _ref =
      FirebaseFirestore.instance.collection('productos');

  // ============================================================
  // 🔥 Obtener TODOS los productos activos (para categoría "todos")
  // ============================================================
  Stream<List<ProductoModel>> obtenerTodos() {
    return _ref
        .where("activo", isEqualTo: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) => ProductoModel.desdeFirestore(doc)).toList();
    });
  }

  // ============================================================
  // 🔥 Obtener productos por categoría (solo activos)
  // ============================================================
  Stream<List<ProductoModel>> obtenerPorCategoria(String categoria) {
    return _ref
        .where("categoria", isEqualTo: categoria)
        .where("activo", isEqualTo: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) => ProductoModel.desdeFirestore(doc)).toList();
    });
  }

  // ============================================================
  // 🔧 Administrador: actualizar producto
  // ============================================================
  Future<void> actualizarProducto(String id, Map<String, dynamic> data) async {
    await _ref.doc(id).update(data);
  }

  // ============================================================
  // 🔧 Administrador: agregar producto
  // ============================================================
  Future<void> agregarProducto(ProductoModel p) async {
    await _ref.add(p.toMap());
  }
}
