import 'package:flutter/material.dart';

// Splash / Auth
import 'splash_pantalla.dart';
import 'login_pantalla.dart';
import 'registro_pantalla.dart';

// Cliente
import 'menu_pantalla.dart';
import 'carrito_pantalla.dart';
import 'checkout_pantalla.dart';
import 'seguimiento_pedido_pantalla.dart';
import 'perfil_pantalla.dart';
import 'editar_perfil_pantalla.dart';
import 'historial_pedidos_pantalla.dart';

// Cocina
import 'cocina_panel_pantalla.dart';

// Repartidor
import 'repartidor_pedidos_pantalla.dart';

// Admin
import 'admin_pantalla.dart';
import 'admin_productos_pantalla.dart';
import 'admin_editar_producto.dart';
import 'admin_agregar_producto.dart';
import 'admin_cupones_pantalla.dart';
import 'admin_metricas_pantalla.dart';
import 'admin_empleados_pantalla.dart';

class AppRutas {
  // =============================
  //          RUTAS PRINCIPALES
  // =============================
  static const rutaSplash = '/';
  static const rutaLogin = '/login';
  static const rutaRegistro = '/registro';

  // =============================
  //            CLIENTE
  // =============================
  static const rutaClienteHome = '/cliente_home';
  static const rutaMenu = '/menu';
  static const rutaCarrito = '/carrito';
  static const rutaCheckout = '/checkout';
  static const rutaSeguimiento = '/seguimiento';

  static const rutaPerfil = '/perfil';
  static const rutaEditarPerfil = '/editarPerfil';
  static const rutaHistorial = '/historial';

  // =============================
  //            COCINA
  // =============================
  static const rutaCocina = '/cocina';

  // =============================
  //          REPARTIDOR
  // =============================
  static const rutaRepartidor = '/repartidor';

  // =============================
  //             ADMIN
  // =============================
  static const rutaAdmin = '/admin';
  static const rutaAdminProductos = '/adminProductos';
  static const rutaAdminCupones = '/adminCupones';
  static const rutaAdminMetricas = '/adminMetricas';
  static const rutaAdminEmpleados = '/adminEmpleados';
  

  static Map<String, WidgetBuilder> obtenerRutas() {
    return {
      // Splash / Auth
      rutaSplash: (_) => const SplashPantalla(),
      rutaLogin: (_) => const LoginPantalla(),
      rutaRegistro: (_) => const RegistroPantalla(),

      // Cliente
      rutaMenu: (_) => const MenuPantalla(),
      rutaCarrito: (_) => const CarritoPantalla(),
      rutaCheckout: (_) => const CheckoutPantalla(),
      rutaSeguimiento: (_) => const SeguimientoPedidoPantalla(),

      rutaPerfil: (_) => const PerfilPantalla(),
      rutaEditarPerfil: (_) => const EditarPerfilPantalla(),
      rutaHistorial: (_) => const HistorialPedidosPantalla(),

      // Cocina
      rutaCocina: (_) => const CocinaPanelPantalla(),

      // Repartidor
      rutaRepartidor: (_) => const RepartidorPedidosPantalla(),

      // Admin
      rutaAdmin: (_) => const AdminPantalla(),
      rutaAdminProductos: (_) => const AdminProductosPantalla(),
      rutaAdminCupones: (_) => const AdminCuponesPantalla(),
      rutaAdminMetricas: (_) => const AdminMetricasPantalla(),
      rutaAdminEmpleados: (_) => const AdminEmpleadosPantalla(),
    };
  }
}
