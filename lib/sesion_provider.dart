import 'package:flutter/material.dart';

class SesionProvider extends ChangeNotifier {
  String? _uid;
  String? _rol; // 'cliente', 'cocina', 'repartidor', 'admin'

  String? get uid => _uid;
  String? get rol => _rol;

  void establecerSesion(String uid, String rol) {
    _uid = uid;
    _rol = rol;
    notifyListeners();
  }

  void cerrarSesion() {
    _uid = null;
    _rol = null;
    notifyListeners();
  }
}
