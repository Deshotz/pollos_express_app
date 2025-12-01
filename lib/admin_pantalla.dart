import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_rutas.dart';

class AdminPantalla extends StatelessWidget {
  const AdminPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel Administrador"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _item(
            context,
            "Gestionar Productos",
            Icons.fastfood,
            AppRutas.rutaAdminProductos,
          ),

          _item(
            context,
            "Gestionar Cupones",
            Icons.sell,
            AppRutas.rutaAdminCupones,
          ),

          _item(
            context,
            "Métricas del Día",
            Icons.analytics,
            AppRutas.rutaAdminMetricas,
          ),

          _item(
            context,
            "Gestionar Empleados",
            Icons.people,
            AppRutas.rutaAdminEmpleados,
          ),

          const SizedBox(height: 25),
          const Divider(height: 30),

          // 🔥 BOTÓN CERRAR SESIÓN
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "Cerrar sesión",
              style: TextStyle(
                fontSize: 17,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
            onTap: () => _cerrarSesion(context),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    String titulo,
    IconData icono,
    String ruta,
  ) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Icon(icono, size: 32),
        title: Text(
          titulo,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => Navigator.pushNamed(context, ruta),
      ),
    );
  }

  // ===========================
  // 🔥 CERRAR SESIÓN SEGURO
  // ===========================
  void _cerrarSesion(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    // Asegura que el estado se actualice correctamente
    await FirebaseAuth.instance.authStateChanges().first;

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRutas.rutaLogin,
      (route) => false,
    );
  }
}
