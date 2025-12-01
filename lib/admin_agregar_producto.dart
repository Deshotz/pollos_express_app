import 'package:flutter/material.dart';
import 'producto_model.dart';
import 'productos_servicio.dart';

class AdminAgregarProducto extends StatefulWidget {
  const AdminAgregarProducto({super.key});

  @override
  State<AdminAgregarProducto> createState() => _AdminAgregarProductoState();
}

class _AdminAgregarProductoState extends State<AdminAgregarProducto> {
  final nombre = TextEditingController();
  final descripcion = TextEditingController();
  final categoria = TextEditingController();
  final precio = TextEditingController();
  final imagen = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final servicio = ProductosServicio();

    return Scaffold(
      appBar: AppBar(title: const Text("Agregar Producto")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(controller: nombre, decoration: const InputDecoration(labelText: "Nombre")),
            TextField(controller: descripcion, decoration: const InputDecoration(labelText: "Descripción")),
            TextField(controller: categoria, decoration: const InputDecoration(labelText: "Categoría (brasa/spiedo/combo)")),
            TextField(controller: precio, decoration: const InputDecoration(labelText: "Precio")),
            TextField(controller: imagen, decoration: const InputDecoration(labelText: "URL Imagen")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final p = ProductoModel(
                  id: "",
                  nombre: nombre.text,
                  descripcion: descripcion.text,
                  categoria: categoria.text,
                  precio: double.tryParse(precio.text) ?? 0,
                  imagenUrl: imagen.text,
                  activo: true,
                );

                await servicio.agregarProducto(p);
                Navigator.pop(context);
              },
              child: const Text("Guardar"),
            ),
          ],
        ),
      ),
    );
  }
}
