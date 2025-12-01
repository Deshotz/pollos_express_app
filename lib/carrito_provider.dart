import 'package:flutter/material.dart';
import 'carrito_item.dart';
import 'producto_model.dart';

class CarritoProvider extends ChangeNotifier {
  final Map<String, CarritoItem> _items = {};

  Map<String, CarritoItem> get items => _items;

  int get cantidadTotalItems {
    int total = 0;
    for (final item in _items.values) {
      total += item.cantidad;
    }
    return total;
  }

  double get totalPagar {
    double total = 0;
    for (final item in _items.values) {
      total += item.subtotal;
    }
    return total;
  }

  void agregarProducto(ProductoModel producto) {
    if (_items.containsKey(producto.id)) {
      _items[producto.id]!.cantidad++;
    } else {
      _items[producto.id] = CarritoItem(producto: producto, cantidad: 1);
    }
    notifyListeners();
  }

  void quitarUnidad(String idProducto) {
    if (!_items.containsKey(idProducto)) return;

    if (_items[idProducto]!.cantidad > 1) {
      _items[idProducto]!.cantidad--;
    } else {
      _items.remove(idProducto);
    }
    notifyListeners();
  }

  void eliminarProducto(String idProducto) {
    if (_items.containsKey(idProducto)) {
      _items.remove(idProducto);
      notifyListeners();
    }
  }

  void vaciarCarrito() {
    _items.clear();
    notifyListeners();
  }
}
