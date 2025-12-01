import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_rutas.dart';

class PerfilPantalla extends StatefulWidget {
  const PerfilPantalla({super.key});

  @override
  State<PerfilPantalla> createState() => _PerfilPantallaState();
}

class _PerfilPantallaState extends State<PerfilPantalla> {
  String nombre = "";
  String telefono = "";
  String direccion = "";
  String correo = "";

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snap = await FirebaseFirestore.instance
        .collection("usuarios")
        .doc(uid)
        .get();

    setState(() {
      nombre = snap["nombre"] ?? "";
      telefono = snap["telefono"] ?? "";
      direccion = snap["direccion"] ?? "";
      correo = snap["correo"] ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mi Perfil")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[300],
              child: const Icon(
                Icons.person,
                size: 60,
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 20),

          _itemDato("Nombre", nombre),
          _itemDato("Correo", correo),
          _itemDato("Teléfono", telefono),
          _itemDato("Dirección", direccion),

          const SizedBox(height: 20),

          _botonAccion(
            icon: Icons.edit,
            titulo: "Editar perfil",
            onTap: () =>
                Navigator.pushNamed(context, AppRutas.rutaEditarPerfil),
          ),

          _botonAccion(
            icon: Icons.lock_reset,
            titulo: "Cambiar contraseña",
            onTap: enviarCorreoRecuperacion,
          ),

          _botonAccion(
            icon: Icons.receipt_long,
            titulo: "Historial de pedidos",
            onTap: () =>
                Navigator.pushNamed(context, AppRutas.rutaHistorial),
          ),

          _botonAccion(
            icon: Icons.exit_to_app,
            titulo: "Cerrar sesión",
            onTap: cerrarSesion,
          ),

          _botonAccion(
            icon: Icons.delete_forever,
            titulo: "Eliminar cuenta",
            color: Colors.red,
            onTap: eliminarCuenta,
          ),
        ],
      ),
    );
  }

  Widget _itemDato(String titulo, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          valor,
          style: const TextStyle(fontSize: 15),
        ),
        const Divider(),
      ],
    );
  }

  Widget _botonAccion({
    required IconData icon,
    required String titulo,
    required VoidCallback onTap,
    Color color = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        titulo,
        style: TextStyle(fontSize: 16, color: color),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  // ============================
  // CAMBIAR CONTRASEÑA
  // ============================
  void enviarCorreoRecuperacion() async {
    if (correo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se encontró el correo del usuario")),
      );
      return;
    }

    await FirebaseAuth.instance.sendPasswordResetEmail(email: correo);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Se envió un correo para cambiar contraseña"),
      ),
    );
  }

  // ============================
  // CERRAR SESIÓN (CORREGIDO)
  // ============================
  void cerrarSesion() async {
    await FirebaseAuth.instance.signOut();

    // Asegura que FirebaseAuth refresque el estado real
    await FirebaseAuth.instance.authStateChanges().first;

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRutas.rutaLogin,
      (route) => false,
    );
  }

  // ============================
  // ELIMINAR CUENTA
  // ============================
  void eliminarCuenta() async {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) return;

    final uid = usuario.uid;

    try {
      await FirebaseFirestore.instance
          .collection("usuarios")
          .doc(uid)
          .delete();

      await usuario.delete();

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRutas.rutaLogin,
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Debes volver a iniciar sesión para eliminar tu cuenta."),
        ),
      );
    }
  }
}
