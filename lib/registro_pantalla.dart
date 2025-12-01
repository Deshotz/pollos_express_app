import 'package:flutter/material.dart';
import 'auth_servicio.dart';

class RegistroPantalla extends StatefulWidget {
  const RegistroPantalla({super.key});

  @override
  State<RegistroPantalla> createState() => _RegistroPantallaState();
}

class _RegistroPantallaState extends State<RegistroPantalla> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = AuthServicio();

    return Scaffold(
      appBar: AppBar(title: const Text("Crear cuenta")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: "Correo")),
            TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Contraseña")),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                final error = await auth.registrar(
                  emailCtrl.text.trim(),
                  passCtrl.text.trim(),
                );

                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error)),
                  );
                  return;
                }

                Navigator.pop(context);
              },
              child: const Text("Registrar"),
            )
          ],
        ),
      ),
    );
  }
}
