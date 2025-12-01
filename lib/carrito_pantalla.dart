import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'carrito_provider.dart';
import 'app_rutas.dart';

class CarritoPantalla extends StatelessWidget {
  const CarritoPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final carrito = Provider.of<CarritoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mi carrito"),
        actions: [
          if (carrito.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                carrito.vaciarCarrito();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Carrito vaciado")),
                );
              },
            ),
        ],
      ),
      body: carrito.items.isEmpty
          ? const Center(child: Text("Tu carrito está vacío"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: carrito.items.length,
                    itemBuilder: (_, index) {
                      final item = carrito.items.values.elementAt(index);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),

                            // IMAGEN
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.producto.imagenUrl,
                                width: 55,
                                height: 55,
                                fit: BoxFit.cover,
                              ),
                            ),

                            // TITULO + SUBTITULO
                            title: Text(
                              item.producto.nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                "S/ ${item.producto.precio.toStringAsFixed(2)} x ${item.cantidad}\n"
                                "Subtotal: S/ ${item.subtotal.toStringAsFixed(2)}",
                                style: const TextStyle(height: 1.3),
                              ),
                            ),
                            isThreeLine: true,

                            // COLUMNA TRAILING – SIN OVERFLOW
                            trailing: SizedBox(
                              width: 78, // evita overflow
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // BOTONES DE SUMAR / RESTAR
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          carrito.quitarUnidad(item.producto.id);
                                        },
                                        child: const Icon(
                                          Icons.remove_circle_outline,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item.cantidad.toString(),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () {
                                          carrito.agregarProducto(item.producto);
                                        },
                                        child: const Icon(
                                          Icons.add_circle_outline,
                                          size: 22,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // BOTÓN ELIMINAR
                                  GestureDetector(
                                    onTap: () {
                                      carrito.eliminarProducto(item.producto.id);
                                    },
                                    child: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ✔ TOTAL Y BOTÓN DE PAGO
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Total a pagar: S/ ${carrito.totalPagar.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRutas.rutaCheckout,
                            );
                          },
                          child: const Text("Continuar al pago"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
