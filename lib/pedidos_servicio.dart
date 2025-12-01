import 'package:cloud_firestore/cloud_firestore.dart';
import 'pedido_model.dart';

class PedidosServicio {
  final CollectionReference _ref =
      FirebaseFirestore.instance.collection('pedidos');

  // =======================
  //      CREAR PEDIDO
  // =======================
  Future<String> crearPedido(PedidoModel pedido) async {
    final doc = await _ref.add(pedido.toMap());
    return doc.id;
  }

  // =======================
  //   CLIENTE - SEGUIMIENTO
  // =======================
  Stream<Map<String, dynamic>?> obtenerPedidoPorId(String idPedido) {
    return _ref.doc(idPedido).snapshots().map((doc) {
      if (!doc.exists) return null;
      return doc.data() as Map<String, dynamic>;
    });
  }

  // =======================
  //     PANEL DE COCINA
  // =======================
  Stream<List<Map<String, dynamic>>> obtenerPedidosCocina() {
    return _ref
        .where('estado', whereIn: ['pendiente', 'enPreparacion'])
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) {
        return {
          "id": d.id,
          ...d.data() as Map<String, dynamic>,
        };
      }).toList();
    });
  }

  Future<void> actualizarEstado(String idPedido, String nuevoEstado) async {
    await _ref.doc(idPedido).update({'estado': nuevoEstado});
  }

  // =======================
  //    PANEL REPARTIDOR
  // =======================

  // Obtener pedidos listos para repartir
  Stream<List<Map<String, dynamic>>> obtenerPedidosRepartidor() {
    return _ref
        .where('estado', isEqualTo: 'listo')
        .snapshots()
        .map((snap) {
      return snap.docs.map((d) {
        return {
          "id": d.id,
          ...d.data() as Map<String, dynamic>,
        };
      }).toList();
    });
  }

  // Cambiar estado del pedido (repartidor)
  Future<void> cambiarEstado(String idPedido, String nuevoEstado) async {
    await _ref.doc(idPedido).update({'estado': nuevoEstado});
  }
}
