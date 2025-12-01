import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'carrito_provider.dart';
import 'cupones_servicio.dart';
import 'pedidos_servicio.dart';
import 'pedido_model.dart';
import 'sesion_provider.dart';
import 'app_rutas.dart';

class CheckoutPantalla extends StatefulWidget {
  const CheckoutPantalla({super.key});

  @override
  State<CheckoutPantalla> createState() => _CheckoutPantallaState();
}

class _CheckoutPantallaState extends State<CheckoutPantalla> {
  String tipoEntrega = "delivery";
  final _direccionCtrl = TextEditingController();
  DateTime? fechaSeleccionada;

  final _cuponCtrl = TextEditingController();
  double descuento = 0;
  String? cuponAplicado;

  bool cargando = false;

  @override
  void dispose() {
    _direccionCtrl.dispose();
    _cuponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final carrito = Provider.of<CarritoProvider>(context);
    final sesion = Provider.of<SesionProvider>(context);

    double totalCarrito = carrito.totalPagar;
    double totalFinal = totalCarrito;

    if (descuento > 0) {
      totalFinal = totalCarrito - (totalCarrito * descuento / 100);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Finalizar pedido"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // TIPO ENTREGA
          const Text(
            "Método de entrega",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              Radio(
                value: "delivery",
                groupValue: tipoEntrega,
                onChanged: (v) {
                  setState(() => tipoEntrega = v.toString());
                },
              ),
              const Text("Delivery"),

              Radio(
                value: "recojo",
                groupValue: tipoEntrega,
                onChanged: (v) {
                  setState(() => tipoEntrega = v.toString());
                },
              ),
              const Text("Recojo"),
            ],
          ),
          if (tipoEntrega == "delivery")
            TextField(
              controller: _direccionCtrl,
              decoration: const InputDecoration(
                labelText: "Dirección del delivery",
              ),
            ),

          const SizedBox(height: 20),

          // FECHA/HORA
          const Text(
            "Programar hora",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          ElevatedButton(
            onPressed: seleccionarFecha,
            child: Text(
              fechaSeleccionada == null
                  ? "Seleccionar fecha y hora"
                  : DateFormat("dd/MM/yyyy HH:mm").format(fechaSeleccionada!),
            ),
          ),

          const SizedBox(height: 20),

          // CUPÓN
          const Text(
            "Cupón de descuento",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cuponCtrl,
                  decoration: const InputDecoration(
                    labelText: "Código",
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: aplicarCupon,
                child: const Text("Aplicar"),
              ),
            ],
          ),
          if (cuponAplicado != null)
            Text(
              "Cupón aplicado: $cuponAplicado ( -$descuento% )",
              style: const TextStyle(color: Colors.green),
            ),

          const SizedBox(height: 20),

          // RESUMEN
          const Text(
            "Resumen",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text("Total carrito: S/ ${totalCarrito.toStringAsFixed(2)}"),
          if (descuento > 0)
            Text("Descuento aplicado: $descuento%"),
          const SizedBox(height: 6),
          Text(
            "Total a pagar: S/ ${totalFinal.toStringAsFixed(2)}",
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          cargando
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: () async {
                    await confirmarPedido(
                      carrito: carrito,
                      sesion: sesion,
                      totalFinal: totalFinal,
                    );
                  },
                  child: const Text("Confirmar pedido"),
                ),
        ],
      ),
    );
  }

  // SELECCIONAR FECHA
  Future<void> seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3)),
    );

    if (fecha == null) return;

    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (hora == null) return;

    setState(() {
      fechaSeleccionada = DateTime(
        fecha.year,
        fecha.month,
        fecha.day,
        hora.hour,
        hora.minute,
      );
    });
  }

  // CUPÓN
  Future<void> aplicarCupon() async {
    final codigo = _cuponCtrl.text.trim();
    if (codigo.isEmpty) return;

    final servicio = CuponesServicio();
    final data = await servicio.validarCupon(codigo);

    if (data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cupón inválido o inactivo")),
      );
      return;
    }

    setState(() {
      cuponAplicado = codigo;
      descuento = (data['porcentaje'] ?? 0).toDouble();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cupón aplicado")),
    );
  }

  // CONFIRMAR PEDIDO
  Future<void> confirmarPedido({
    required CarritoProvider carrito,
    required SesionProvider sesion,
    required double totalFinal,
  }) async {
    if (fechaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona fecha y hora")),
      );
      return;
    }

    setState(() => cargando = true);

    final itemsMapeados = carrito.items.values.map((item) {
      return {
        'idProducto': item.producto.id,
        'nombre': item.producto.nombre,
        'cantidad': item.cantidad,
        'precio': item.producto.precio,
        'subtotal': item.subtotal,
      };
    }).toList();

    final pedido = PedidoModel(
      idCliente: sesion.uid ?? "sin_uid",
      items: itemsMapeados,
      total: totalFinal,
      tipoEntrega: tipoEntrega,
      fechaProgramada: fechaSeleccionada!,
      estado: "pendiente",
      cuponAplicado: cuponAplicado,
      descuento: descuento,
    );

    final servicio = PedidosServicio();
    final idPedido = await servicio.crearPedido(pedido);

    carrito.vaciarCarrito();

    setState(() => cargando = false);

    Navigator.pushNamed(context, AppRutas.rutaSeguimiento,
        arguments: idPedido);
  }
}
