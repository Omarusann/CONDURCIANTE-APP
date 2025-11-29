// 'material.dart' es para los widgets de diseño de Material Design.
// 'provider.dart' es para la gestión de estado que conecta ViewModel y Vista.
import 'package:condurciante/vistaModelos/AlertasComercianteViewModel.dart';
import 'package:condurciante/vistaModelos/OfertaConductorViewModel.dart';
import 'package:condurciante/vistaModelos/OfertaViewModel.dart';
import 'package:condurciante/vistas/AcuerdosView.dart';
import 'package:condurciante/vistas/AlertasComercianteView.dart';
import 'package:condurciante/vistas/OfertaView.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Importamos nuestros propios archivos: la Vista y el ViewModel.
// Es buena práctica usar rutas relativas.
import 'modelos/VehiculoModel.dart';
import 'vistaModelos/OfertaViewModel.dart';
import 'vistas/ViajeView.dart';
import 'vistaModelos/ViajeViewModel.dart';
import 'modelos/RolModel.dart';
import 'vistaModelos/RolViewModel.dart';
import 'vistas/RolView.dart';
import 'vistas/VehiculoView.dart';
import 'vistas/ConductorView.dart';
import 'vistaModelos/ConductorViewModel.dart';
import 'vistaModelos/VehiculoViewModel.dart';
import 'vistaModelos/UsuarioViewModel.dart';
import 'vistas/LoginView.dart';
import 'vistas/RegistroView.dart';
import 'vistas/UsuarioView.dart';
// El punto de entrada principal de toda la aplicación.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => UsuarioViewModel()),
        ChangeNotifierProvider(create: (context) => RolViewModel()),
        ChangeNotifierProvider(create: (context) => ViajeViewModel()),
        ChangeNotifierProvider(create: (context) => ConductorViewModel()),
        ChangeNotifierProvider(create: (context) => OfertaConductorViewModel()),
        ChangeNotifierProxyProvider<UsuarioViewModel, AlertasComercianteViewModel>(
          // 1. Al inicio creamos uno con ID 0 (para que no falle al arrancar)
          create: (_) => AlertasComercianteViewModel(comercianteId: 0),

          // 2. Cuando el Usuario cambie (login/logout), actualizamos el VM de Alertas con el ID real
          update: (_, usuarioVM, alertasVM) {
            final id = usuarioVM.idComerciante ?? 0;
            // Retornamos una nueva instancia con el ID actualizado
            return AlertasComercianteViewModel(comercianteId: id);
          },
        ),
        // PROVIDER PARA OFERTAS
        ChangeNotifierProxyProvider<UsuarioViewModel, OfertaViewModel>(
          create: (_) => OfertaViewModel(idComerciante: 0),
          update: (_, usuarioVM, ofertaVM) {
            final id = usuarioVM.idComerciante ?? 0;

            print("🔥 ID COMERCIANTE EN PROVIDER: $id");

            if (ofertaVM == null) {
              return OfertaViewModel(idComerciante: id);
            }

            ofertaVM.idComerciante = id;
            return ofertaVM;
          },
        ),

        // PROVIDER PARA VEHÍCULO (CORREGIDO)
        ChangeNotifierProxyProvider<UsuarioViewModel, VehiculoViewModel>(
          create: (_) => VehiculoViewModel(null),

          update: (_, usuarioVM, vehiculoVM) {
            vehiculoVM ??= VehiculoViewModel(usuarioVM);
            vehiculoVM.usuarioVM = usuarioVM;
            return vehiculoVM;
          },
        ),
      ],

      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Condurciante',

        initialRoute: "/registro",

        routes: {
          "/login": (context) => LoginView(),
          "/registro": (context) => RegistroView(),
          "/seleccionarRol": (context) => RolView(),
          "/viaje": (context) => ViajeView(),
          "/vehiculo": (context) => VehiculoView(),
          "/conductor": (context) => ConductorView(),
          "/oferta": (context) => OfertaView(),
          "/alertas": (context) => AlertasComercianteView(),
          "/acuerdo": (context) => AcuerdosView(),
          "/usuario": (context) => UsuarioView(),
        },
      ),
    );
  }
}