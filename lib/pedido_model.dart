import 'package:cloud_firestore/cloud_firestore.dart';

class PedidoModel {
  final String idCliente;
  final List<Map<String, dynamic>> items; 
  final double total;
  final String tipoEntrega; // delivery / recojo
  final DateTime fechaProgramada;
  final String estado; // pendiente / enPreparacion / listo / enRuta / entregado
  final String? cuponAplicado;
  final double? descuento;

  PedidoModel({
    required this.idCliente,
    required this.items,
    required this.total,
    required this.tipoEntrega,
    required this.fechaProgramada,
    required this.estado,
    this.cuponAplicado,
    this.descuento,
  });

  Map<String, dynamic> toMap() {
    return {
      'idCliente': idCliente,
      'items': items,
      'total': total,
      'tipoEntrega': tipoEntrega,
      'fechaProgramada': fechaProgramada,
      'estado': estado,
      'cuponAplicado': cuponAplicado,
      'descuento': descuento,
      'creadoEn': Timestamp.now(),
    };
  }
}
