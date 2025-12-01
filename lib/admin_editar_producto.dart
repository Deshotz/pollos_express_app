import 'package:flutter/material.dart';
import 'producto_model.dart';
import 'productos_servicio.dart';

class AdminEditarProducto extends StatefulWidget {
  final ProductoModel producto;

  const AdminEditarProducto({super.key, required this.producto});

  @override
  State<AdminEditarProducto> createState() => _AdminEditarProductoState();
}

class _AdminEditarProductoState extends State<AdminEditarProducto> {
  late TextEditingController nombre;
  late TextEditingController descripcion;
  late TextEditingController precio;
  late TextEditingController imagen;

  @override
  void initState() {
    super.initState();
    nombre = TextEditingController(text: widget.producto.nombre);
    descripcion = TextEditingController(text: widget.producto.descripcion);
    precio = TextEditingController(text: widget.producto.precio.toString());
    imagen = TextEditingController(text: widget.producto.imagenUrl);
  }

  @override
  Widget build(BuildContext context) {
    final servicio = ProductosServicio();

    return Scaffold(
      appBar: AppBar(title: const Text("Editar Producto")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(controller: nombre, decoration: const InputDecoration(labelText: "Nombre")),
            TextField(controller: descripcion, decoration: const InputDecoration(labelText: "Descripción")),
            TextField(controller: precio, decoration: const InputDecoration(labelText: "Precio")),
            TextField(controller: imagen, decoration: const InputDecoration(labelText: "URL Imagen")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await servicio.actualizarProducto(widget.producto.id, {
                  "nombre": nombre.text,
                  "descripcion": descripcion.text,
                  "precio": double.tryParse(precio.text) ?? widget.producto.precio,
                  "imagenUrl": imagen.text,
                });

                Navigator.pop(context);
              },
              child: const Text("Guardar Cambios"),
            ),
          ],
        ),
      ),
    );
  }
}
