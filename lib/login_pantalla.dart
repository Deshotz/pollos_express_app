import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_rutas.dart';
import 'auth_servicio.dart';

class LoginPantalla extends StatefulWidget {
  const LoginPantalla({super.key});

  @override
  State<LoginPantalla> createState() => _LoginPantallaState();
}

class _LoginPantallaState extends State<LoginPantalla> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool cargando = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Iniciar Sesión")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Correo"),
            ),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Contraseña"),
            ),
            const SizedBox(height: 20),

            // BOTÓN DE INGRESAR
            cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: iniciarSesion,
                    child: const Text("Ingresar"),
                  ),

            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRutas.rutaRegistro);
              },
              child: const Text("Crear cuenta"),
            )
          ],
        ),
      ),
    );
  }

  Future<void> iniciarSesion() async {
    setState(() => cargando = true);

    try {
      // 1) LOGIN
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
      );

      // 2) OBTENER ROL DESDE FIRESTORE
      final uid = cred.user!.uid;
      final snap = await FirebaseFirestore.instance
          .collection("usuarios")
          .doc(uid)
          .get();

      final rol = snap["rol"];

      if (!mounted) return;

      // 3) REDIRIGIR SEGÚN ROL (ELIMINA TODO LO ANTERIOR)
      switch (rol) {
        case "cliente":
          Navigator.pushNamedAndRemoveUntil(
              context, AppRutas.rutaMenu, (_) => false);
          break;

        case "admin":
          Navigator.pushNamedAndRemoveUntil(
              context, AppRutas.rutaAdmin, (_) => false);
          break;

        case "cocina":
          Navigator.pushNamedAndRemoveUntil(
              context, AppRutas.rutaCocina, (_) => false);
          break;

        case "repartidor":
          Navigator.pushNamedAndRemoveUntil(
              context, AppRutas.rutaRepartidor, (_) => false);
          break;

        default:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Rol inválido o no encontrado.")),
          );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => cargando = false);
  }
}
