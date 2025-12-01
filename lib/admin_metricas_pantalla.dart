import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminMetricasPantalla extends StatelessWidget {
  const AdminMetricasPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Métricas del Día")),
      body: FutureBuilder(
        future: obtenerMetricas(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _card("Pedidos del día", data["totalPedidos"].toString()),
                _card("Total vendido", "S/ ${data["totalVendido"].toStringAsFixed(2)}"),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(String titulo, String valor) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        title: Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        trailing: Text(valor, style: const TextStyle(fontSize: 20)),
      ),
    );
  }

  Future<Map<String, dynamic>> obtenerMetricas() async {
    final hoy = DateTime.now();
    final inicio = DateTime(hoy.year, hoy.month, hoy.day);

    final q = await FirebaseFirestore.instance
        .collection('pedidos')
        .where('fechaProgramada', isGreaterThanOrEqualTo: inicio)
        .get();

    double total = 0;
    for (var doc in q.docs) {
      total += (doc.data()["total"] ?? 0).toDouble();
    }

    return {
      "totalPedidos": q.docs.length,
      "totalVendido": total,
    };
  }
}
