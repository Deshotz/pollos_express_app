import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'productos_servicio.dart';
import 'producto_model.dart';
import 'carrito_provider.dart';

class MenuPantalla extends StatefulWidget {
  const MenuPantalla({super.key});

  @override
  State<MenuPantalla> createState() => _MenuPantallaState();
}

class _MenuPantallaState extends State<MenuPantalla> {
  String categoria = "todos";
  String busqueda = "";

  @override
  Widget build(BuildContext context) {
    final servicio = ProductosServicio();

    return Scaffold(
      // ============================
      //        APP BAR
      // ============================
      appBar: AppBar(
        title: const Text("Menú PollosExpress"),
        actions: [
          // PERFIL 👤
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, "/perfil"),
          ),

          // CARRITO 🛒 con contador
          Consumer<CarritoProvider>(
            builder: (_, carrito, __) {
              int total = carrito.items.length;

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () =>
                        Navigator.pushNamed(context, "/carrito"),
                  ),
                  if (total > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          total.toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          // ============================
          //     BARRA DE BUSQUEDA
          // ============================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Buscar producto...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (valor) {
                setState(() => busqueda = valor.toLowerCase());
              },
            ),
          ),

          const SizedBox(height: 10),

          // ============================
          //     BOTONES DE CATEGORÍA
          // ============================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _botonCategoria("todos", "Todos"),
              _botonCategoria("brasa", "A la brasa"),
              _botonCategoria("spiedo", "Al spiedo"),
              _botonCategoria("combo", "Combos"),
            ],
          ),

          const SizedBox(height: 10),

          // ============================
          //     LISTA DE PRODUCTOS
          // ============================
          Expanded(
            child: StreamBuilder<List<ProductoModel>>(
              stream: categoria == "todos"
                  ? servicio.obtenerTodos()
                  : servicio.obtenerPorCategoria(categoria),
              builder: (_, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child: Text("No hay productos disponibles"));
                }

                List<ProductoModel> productos = snapshot.data!;

                // Filtro de búsqueda
                if (busqueda.isNotEmpty) {
                  productos = productos.where((p) {
                    return p.nombre.toLowerCase().contains(busqueda) ||
                        p.descripcion.toLowerCase().contains(busqueda);
                  }).toList();
                }

                if (productos.isEmpty) {
                  return const Center(
                      child: Text("No se encontraron resultados"));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: productos.length,
                  itemBuilder: (_, i) => _itemProducto(productos[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================
  //     BOTON DE CATEGORIA
  // ============================
  Widget _botonCategoria(String id, String nombre) {
    final activo = categoria == id;

    return GestureDetector(
      onTap: () => setState(() => categoria = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? Colors.deepOrange : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          nombre,
          style: TextStyle(
            color: activo ? Colors.white : Colors.black87,
            fontWeight: activo ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ============================
  //       TARJETA PRODUCTO
  // ============================
  Widget _itemProducto(ProductoModel p) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                p.imagenUrl,
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              p.nombre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Expanded(
              child: Text(
                p.descripcion,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),

            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "S/ ${p.precio.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final carrito =
                        Provider.of<CarritoProvider>(context, listen: false);
                    carrito.agregarProducto(p);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${p.nombre} agregado al carrito"),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 5),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: const Text("Agregar"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
