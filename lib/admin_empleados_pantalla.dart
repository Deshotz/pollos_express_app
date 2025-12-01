import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminEmpleadosPantalla extends StatefulWidget {
  const AdminEmpleadosPantalla({super.key});

  @override
  State<AdminEmpleadosPantalla> createState() => _AdminEmpleadosPantallaState();
}

class _AdminEmpleadosPantallaState extends State<AdminEmpleadosPantalla> {
  final emailCtrl = TextEditingController();
  final passCtrl  = TextEditingController();
  String rol = "cocina";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gestionar empleados")),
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

            const SizedBox(height: 10),

            DropdownButton<String>(
              value: rol,
              items: const [
                DropdownMenuItem(value: "cocina", child: Text("Cocina")),
                DropdownMenuItem(value: "repartidor", child: Text("Repartidor")),
              ],
              onChanged: (v) => setState(() => rol = v!),
            ),

            ElevatedButton(
              onPressed: crearEmpleado,
              child: const Text("Crear cuenta"),
            ),

            const SizedBox(height: 20),

            const Divider(),
            const Text("Empleados registrados", style: TextStyle(fontSize: 18)),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("usuarios")
                    .where("rol", whereIn: ["cocina", "repartidor"])
                    .snapshots(),
                builder: (_, s) {
                  if (!s.hasData) return const Center(child: CircularProgressIndicator());

                  final docs = s.data!.docs;

                  return ListView(
                    children: docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;

                      return ListTile(
                        title: Text(data["email"]),
                        subtitle: Text("Rol: ${data["rol"]}"),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> crearEmpleado() async {
    try {
      // Crear usuario en Firebase Auth
      final cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: emailCtrl.text, password: passCtrl.text);

      // Guardarlo en Firestore
      await FirebaseFirestore.instance
          .collection("usuarios")
          .doc(cred.user!.uid)
          .set({
        "email": emailCtrl.text,
        "rol": rol,
      });

      emailCtrl.clear();
      passCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Usuario creado")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }
}
