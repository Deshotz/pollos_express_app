import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'pedidos_servicio.dart';
import 'app_rutas.dart';

class RepartidorPedidosPantalla extends StatelessWidget {
  const RepartidorPedidosPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final servicio = PedidosServicio();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel del Repartidor"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _cerrarSesion(context),
          )
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: servicio.obtenerPedidosRepartidor(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pedidos = snapshot.data!;

          if (pedidos.isEmpty) {
            return const Center(
              child: Text(
                "No hay pedidos listos para repartir",
                style: TextStyle(fontSize: 17),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: pedidos.length,
            itemBuilder: (_, i) {
              final p = pedidos[i];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Pedido ID: ${p["id"]}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 6),

                      if (p["tipoEntrega"] == "delivery")
                        Text(
                          "Dirección: ${p["direccion"] ?? "No registrada"}",
                          style: const TextStyle(fontSize: 15),
                        ),

                      const SizedBox(height: 6),

                      Text(
                        "Programado: ${DateFormat("dd/MM HH:mm").format(p['fechaProgramada'].toDate())}",
                        style: const TextStyle(color: Colors.black54),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        "Productos:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      ...List.generate(
                        (p['items'] as List).length,
                        (index) {
                          final item = p['items'][index];
                          return Text("• ${item['nombre']} x${item['cantidad']}");
                        },
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                            ),
                            onPressed: () {
                              servicio.cambiarEstado(p["id"], "enRuta");
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Pedido marcado EN RUTA"),
                                ),
                              );
                            },
                            child: const Text("Marcar: En Ruta"),
                          ),

                          const SizedBox(width: 10),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            onPressed: () {
                              servicio.cambiarEstado(p["id"], "entregado");
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Pedido ENTREGADO"),
                                ),
                              );
                            },
                            child: const Text("Marcar: Entregado"),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ============ 🔥 CERRAR SESIÓN CORRECTO ============
  void _cerrarSesion(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    await FirebaseAuth.instance.authStateChanges().first;

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRutas.rutaLogin,
      (route) => false,
    );
  }
}
