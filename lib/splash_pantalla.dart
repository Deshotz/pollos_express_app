import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_servicio.dart';
import 'app_rutas.dart';

class SplashPantalla extends StatefulWidget {
  const SplashPantalla({super.key});

  @override
  State<SplashPantalla> createState() => _SplashPantallaState();
}

class _SplashPantallaState extends State<SplashPantalla> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), verificarSesion);
  }

  Future<void> verificarSesion() async {
    final auth = AuthServicio();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      _irLogin();
      return;
    }

    final rol = await auth.obtenerRolActual();
    if (!mounted) return;

    switch (rol) {
      case "cliente":
        _ir(AppRutas.rutaMenu);
        break;
      case "admin":
        _ir(AppRutas.rutaAdmin);
        break;
      case "cocina":
        _ir(AppRutas.rutaCocina);
        break;
      case "repartidor":
        _ir(AppRutas.rutaRepartidor);
        break;
      default:
        _irLogin();
    }
  }

  void _ir(String ruta) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      ruta,
      (route) => false,
    );
  }

  void _irLogin() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRutas.rutaLogin,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
