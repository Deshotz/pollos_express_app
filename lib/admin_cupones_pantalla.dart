import 'package:flutter/material.dart';
import 'cupones_servicio.dart';

class AdminCuponesPantalla extends StatefulWidget {
  const AdminCuponesPantalla({super.key});

  @override
  State<AdminCuponesPantalla> createState() => _AdminCuponesPantallaState();
}

class _AdminCuponesPantallaState extends State<AdminCuponesPantalla> {
  final codigo = TextEditingController();
  final descuento = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final servicio = CuponesServicio();

    return Scaffold(
      appBar: AppBar(title: const Text("Gestionar Cupones")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(controller: codigo, decoration: const InputDecoration(labelText: "Código")),
                TextField(controller: descuento, decoration: const InputDecoration(labelText: "Descuento %")),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    final d = double.tryParse(descuento.text) ?? 0;
                    await servicio.agregarCupon(codigo.text, d);
                    codigo.clear();
                    descuento.clear();
                  },
                  child: const Text("Agregar Cupón"),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: servicio.obtenerCupones(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final cupones = snapshot.data!;

                return ListView.builder(
                  itemCount: cupones.length,
                  itemBuilder: (_, i) {
                    final c = cupones[i];

                    return ListTile(
                      title: Text(c["codigo"]),
                      subtitle: Text("Descuento: ${c["descuento"]}%"),
                      trailing: Switch(
                        value: c["activo"],
                        onChanged: (value) {
                          servicio.cambiarEstado(c["id"], value);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
