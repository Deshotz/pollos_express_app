import 'package:flutter/material.dart';
import 'productos_servicio.dart';
import 'producto_model.dart';
import 'admin_editar_producto.dart';
import 'admin_agregar_producto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProductosPantalla extends StatelessWidget {
  const AdminProductosPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final servicio = ProductosServicio();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestionar Productos"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminAgregarProducto()));
            },
          )
        ],
      ),
      body: StreamBuilder<List<ProductoModel>>(
        stream: servicio.obtenerTodos(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final productos = snapshot.data!;

          return ListView.builder(
            itemCount: productos.length,
            itemBuilder: (_, i) {
              final p = productos[i];

              return ListTile(
                leading: CircleAvatar(backgroundImage: NetworkImage(p.imagenUrl)),
                title: Text(p.nombre),
                subtitle: Text("S/ ${p.precio}"),
                trailing: Switch(
                  value: p.activo,
                  onChanged: (value) {
                    FirebaseFirestore.instance
                        .collection('productos')
                        .doc(p.id)
                        .update({"activo": value});
                  },
                ),
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminEditarProducto(producto: p),
                      ));
                },
              );
            },
          );
        },
      ),
    );
  }
}
