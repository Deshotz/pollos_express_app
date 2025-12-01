import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthServicio {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============================
  //        REGISTRO
  // ============================
  Future<String?> registrar(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      // Crear documento del usuario
      await _db.collection("usuarios").doc(uid).set({
        "email": email,
        "rol": "cliente",
        "nombre": "",
        "telefono": "",
        "direccion": "",
        "creado": FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      return _traducirError(e.toString());
    }
  }

  // ============================
  //            LOGIN
  // ============================
  Future<String?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      // Comprobar si existe rol
      final doc = await _db.collection("usuarios").doc(uid).get();

      if (!doc.exists) {
        // Si no existe → crear mínimo rol
        await _db.collection("usuarios").doc(uid).set({
          "email": email,
          "rol": "cliente",
        });
      }

      return null;
    } catch (e) {
      return _traducirError(e.toString());
    }
  }

  // ============================
  //     OBTENER ROL ACTUAL
  // ============================
  Future<String> obtenerRolActual() async {
    final user = _auth.currentUser;
    if (user == null) return "cliente";

    await user.reload(); // 🔥 Actualiza sesión real
    final uid = user.uid;

    final doc = await _db.collection("usuarios").doc(uid).get();
    if (!doc.exists) return "cliente";

    return doc.data()!["rol"] ?? "cliente";
  }

  // ============================
  //            LOGOUT
  // ============================
  Future<void> logout() async {
    await _auth.signOut();
    await _auth.authStateChanges().first; // 🔥 Esperar a que Firebase actualice
  }

  // =======================================================
  //  TRADUCCIÓN DE ERRORES PARA MOSTRAR MENSAJES AMIGABLES
  // =======================================================
  String _traducirError(String error) {
    if (error.contains("wrong-password")) return "Contraseña incorrecta";
    if (error.contains("user-not-found")) return "El usuario no existe";
    if (error.contains("email-already-in-use")) return "El correo ya está registrado";
    if (error.contains("invalid-email")) return "Correo no válido";
    if (error.contains("network-request-failed")) return "Error de conexión";
    return "Error: $error";
  }
}
