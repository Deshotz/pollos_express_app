import 'package:flutter/material.dart';
import 'pedidos_servicio.dart';

class SeguimientoPedidoPantalla extends StatelessWidget {
  const SeguimientoPedidoPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final String idPedido =
        ModalRoute.of(context)!.settings.arguments as String;

    final servicio = PedidosServicio();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Seguimiento del pedido"),
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: servicio.obtenerPedidoPorId(idPedido),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          final estado = data['estado'] ?? "pendiente";

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Pedido: $idPedido",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),

                const Text(
                  "Estado actual:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  formatearEstado(estado),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),

                const SizedBox(height: 30),
                const Text(
                  "Línea de progreso:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                _lineaEstado("pendiente", estado, "Pedido recibido"),
                _lineaEstado("enPreparacion", estado, "En preparación"),
                _lineaEstado("listo", estado, "Listo para envío"),
                _lineaEstado("enRuta", estado, "En ruta"),
                _lineaEstado("entregado", estado, "Entregado"),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _lineaEstado(
      String estadoRequerido, String estadoActual, String titulo) {
    final activo = estadoActual == estadoRequerido ||
        estadoOrden(estadoActual) >= estadoOrden(estadoRequerido);

    return Row(
      children: [
        Icon(
          activo ? Icons.check_circle : Icons.radio_button_unchecked,
          color: activo ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 10),
        Text(
          titulo,
          style: TextStyle(
            fontSize: 16,
            color: activo ? Colors.black : Colors.grey,
            fontWeight: activo ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  String formatearEstado(String estado) {
    switch (estado) {
      case "pendiente":
        return "Pedido recibido";
      case "enPreparacion":
        return "En preparación";
      case "listo":
        return "Listo para envío";
      case "enRuta":
        return "En ruta al destino";
      case "entregado":
        return "Entregado 🎉";
      default:
        return estado;
    }
  }

  int estadoOrden(String estado) {
    switch (estado) {
      case "pendiente":
        return 1;
      case "enPreparacion":
        return 2;
      case "listo":
        return 3;
      case "enRuta":
        return 4;
      case "entregado":
        return 5;
      default:
        return 0;
    }
  }
}
