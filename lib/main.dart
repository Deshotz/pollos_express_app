import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:provider/provider.dart';
import 'sesion_provider.dart';
import 'carrito_provider.dart';

import 'app_rutas.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const PollosExpressApp());
}

class PollosExpressApp extends StatelessWidget {
  const PollosExpressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SesionProvider()),
        ChangeNotifierProvider(create: (_) => CarritoProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PollosExpress',

        // 🔥 Pantalla inicial (SPLASH)
        initialRoute: AppRutas.rutaSplash,

        // 🔥 Todas las rutas de la app
        routes: AppRutas.obtenerRutas(),

        // Tema básico opcional
        theme: ThemeData(
          primarySwatch: Colors.deepOrange,
        ),
      ),
    );
  }
}
