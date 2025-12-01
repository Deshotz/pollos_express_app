import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'pedidos_servicio.dart';
import 'app_rutas.dart';

class CocinaPanelPantalla extends StatelessWidget {
  const CocinaPanelPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final servicio = PedidosServicio();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel de Cocina"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _cerrarSesion(context),
          )
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: servicio.obtenerPedidosCocina(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pedidos = snapshot.data!;

          if (pedidos.isEmpty) {
            return const Center(
              child: Text(
                "No hay pedidos pendientes",
                style: TextStyle(fontSize: 18),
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
                        "Pedido ID: ${p['id']}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "Programado para: ${DateFormat("dd/MM HH:mm").format(p['fechaProgramada'].toDate())}",
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Productos:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),

                      ...List.generate(
                        (p['items'] as List).length,
                        (index) {
                          final item = p['items'][index];
                          return Text("• ${item['nombre']} x${item['cantidad']}");
                        },
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "Estado actual: ${formatearEstado(p['estado'])}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          if (p['estado'] == 'pendiente')
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                              ),
                              onPressed: () {
                                servicio.actualizarEstado(
                                  p['id'],
                                  "enPreparacion",
                                );
                              },
                              child: const Text("Marcar: En Preparación"),
                            ),

                          if (p['estado'] == 'enPreparacion')
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              onPressed: () {
                                servicio.actualizarEstado(
                                  p['id'],
                                  "listo",
                                );
                              },
                              child: const Text("Marcar: Listo"),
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

  // ============ 🔁 FORMATEAR ESTADO ============
  String formatearEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return "Pendiente";
      case 'enPreparacion':
        return "En preparación";
      case 'listo':
        return "Listo para entregar";
      default:
        return estado;
    }
  }
}
