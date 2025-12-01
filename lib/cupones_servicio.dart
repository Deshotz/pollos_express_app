import 'package:cloud_firestore/cloud_firestore.dart';

class CuponesServicio {
  final CollectionReference _ref =
      FirebaseFirestore.instance.collection('cupones');

  // ================================
  //   OBTENER TODOS LOS CUPONES
  // ================================
  Stream<List<Map<String, dynamic>>> obtenerCupones() {
    return _ref.snapshots().map((snap) {
      return snap.docs.map((d) {
        return {
          "id": d.id,
          ...d.data() as Map<String, dynamic>,
        };
      }).toList();
    });
  }

  // ================================
  //      AGREGAR NUEVO CUPÓN
  // ================================
  Future<void> agregarCupon(String codigo, double descuento) async {
    await _ref.add({
      "codigo": codigo,
      "descuento": descuento,
      "activo": true,
    });
  }

  // ================================
  //     ACTIVAR / DESACTIVAR CUPÓN
  // ================================
  Future<void> cambiarEstado(String id, bool activo) async {
    await _ref.doc(id).update({"activo": activo});
  }

  // ================================
  //      VALIDAR CUPÓN (CHECKOUT)
  // ================================
  Future<Map<String, dynamic>?> validarCupon(String codigo) async {
    final q = await _ref
        .where("codigo", isEqualTo: codigo)
        .where("activo", isEqualTo: true)
        .limit(1)
        .get();

    if (q.docs.isEmpty) return null;

    final data = q.docs.first.data() as Map<String, dynamic>;

    return {
      "id": q.docs.first.id,
      ...data,
    };
  }
}
