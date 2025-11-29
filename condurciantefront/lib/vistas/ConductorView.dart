// lib/vistas/ConductorView.dart

import 'package:condurciante/vistas/AlertasComercianteView.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/AcuerdosViewModel.dart';
import '../vistaModelos/AlertasComercianteViewModel.dart';
import '../vistaModelos/ConductorViewModel.dart';
import '../vistaModelos/UsuarioViewModel.dart';
import '../widgets/boton_cambiar_rol.dart';
import 'AcuerdosView.dart';
import 'busqueda_view.dart';
import '../vistas/VehiculoView.dart';
import '../vistas/UsuarioView.dart';
import '../modelos/RolModel.dart';
import '../vistaModelos/RolViewModel.dart';
import '../vistaModelos/VehiculoViewModel.dart';

// Imports de navegación
import 'OfertaConductorView.dart';
import '../vistaModelos/OfertaConductorViewModel.dart';
import 'AlertasComercianteView.dart';


class ConductorView extends StatefulWidget {
  const ConductorView({super.key});

  @override
  State<ConductorView> createState() => _ConductorViewState();
}

class _ConductorViewState extends State<ConductorView> {
  Future<void>? _futurePerfil;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Inicialización del conductor
      context.read<ConductorViewModel>().inicializarUbicacion();

      // Cargar perfil
      final usuarioVM = context.read<UsuarioViewModel>();
      setState(() {
        _futurePerfil = usuarioVM.obtenerPerfil();
      });
    });
  }

  // ───────────────────────────────────────────────
  // DIÁLOGO PARA CAMBIAR CONTRASEÑA
  // ───────────────────────────────────────────────
  void _mostrarDialogoCambiarPass(BuildContext context, UsuarioViewModel vm) {
    final TextEditingController actualCtrl = TextEditingController();
    final TextEditingController nuevaCtrl = TextEditingController();
    final TextEditingController confirmarCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Cambiar Contraseña"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: actualCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Contraseña actual",
                  ),
                ),
                TextField(
                  controller: nuevaCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Nueva contraseña",
                  ),
                ),
                TextField(
                  controller: confirmarCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Confirmar nueva contraseña",
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Guardar"),
              onPressed: () async {
                final actual = actualCtrl.text.trim();
                final nueva = nuevaCtrl.text.trim();
                final confirmar = confirmarCtrl.text.trim();

                if (nueva != confirmar) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("La nueva contraseña no coincide")),
                  );
                  return;
                }

                final ok = await vm.cambiarContrasena(
                  actual: actual,
                  nueva: nueva,
                );

                if (!mounted) return;

                if (ok) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Contraseña actualizada correctamente"),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(vm.errorMessage.isEmpty
                          ? "No se pudo cambiar la contraseña"
                          : vm.errorMessage),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  // ───────────────────────────────────────────────
  // CONFIRMAR ELIMINAR CUENTA
  // ───────────────────────────────────────────────
  void _confirmarEliminar(BuildContext context, UsuarioViewModel vm) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("¿Está seguro de eliminar su cuenta?"),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(context);
                final ok = await vm.eliminarCuenta();
                if (!mounted) return;

                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Cuenta eliminada exitosamente"),
                      backgroundColor: Colors.green,
                    ),
                  );

                  await Future.delayed(const Duration(milliseconds: 800));

                  if (!mounted) return;

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    "/login",
                        (route) => false,
                  );
                }
              },
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }

  void _confirmarEliminarVehiculo(
      BuildContext context, VehiculoViewModel vm, int? idVehiculo, int idConductor) {

    // Aquí ya no bloqueamos aunque idVehiculo sea null

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("¿Está seguro de eliminar su vehículo?"),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                // Si idVehiculo es null, igual podemos llamar al método,
                // y dentro de eliminarVehiculo se puede manejar el null
                final ok = await vm.eliminarVehiculo(idVehiculo, idConductor);

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? "Vehículo eliminado correctamente"
                          : "Vehículo eliminado exitosamente",
                    ),
                    backgroundColor: ok ? Colors.green : Colors.green,
                  ),
                );

                Navigator.pop(context);
              },
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }



  // ───────────────────────────────────────────────
  // MAPA
  // ───────────────────────────────────────────────
  static final LatLngBounds zacatecasBounds = LatLngBounds(
    southwest: const LatLng(22.7000, -102.6500),
    northeast: const LatLng(22.8500, -102.5000),
  );
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(22.774916, -102.586899),
    zoom: 13,
  );

  Widget _buildMapaUI(BuildContext context) {
    final viewModel = context.watch<ConductorViewModel>();
    final Set<Marker> markers = {
      if (viewModel.inicioMarker != null) viewModel.inicioMarker!,
      if (viewModel.destinoMarker != null) viewModel.destinoMarker!,
    };
    final diasDeLaSemana = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: _initialCameraPosition,
          cameraTargetBounds: CameraTargetBounds(zacatecasBounds),
          minMaxZoomPreference: const MinMaxZoomPreference(12, 16),
          myLocationButtonEnabled: true,
          onLongPress: viewModel.onMapLongPress,
          markers: markers,
          polylines: viewModel.polylines,
        ),
        DraggableScrollableSheet(
          initialChildSize: 0.35,
          minChildSize: 0.15,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10.0)],
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16.0),
                children: [
                  Center(
                      child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(12)))),

                  const SizedBox(height: 16),
                  const Text('Panel del Conductor',
                      style:
                      TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),

                  // Campos inicio/destino
                  GestureDetector(
                    child: AbsorbPointer(
                      child: TextField(
                        readOnly: true,
                        controller: TextEditingController(
                            text: viewModel.direccionInicio),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.circle_outlined,
                              color: Colors.green),
                          labelText: 'Punto Inicio',
                          hintText: 'Mantén presionado el mapa',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    child: AbsorbPointer(
                      child: TextField(
                        readOnly: true,
                        controller: TextEditingController(
                            text: viewModel.direccionDestino),
                        decoration: InputDecoration(
                          prefixIcon:
                          const Icon(Icons.location_on, color: Colors.red),
                          labelText: 'Punto Destino',
                          hintText: 'Mantén presionado el mapa',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ),

                  // Tiempo y distancia
                  if (viewModel.duracionEstimada.isNotEmpty &&
                      viewModel.distanciaEstimada.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: colorPrincipal.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: colorPrincipal),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.timer,
                                    color: colorPrincipal, size: 20),
                                const SizedBox(width: 8),
                                Text(viewModel.duracionEstimada,
                                    style: const TextStyle(
                                        color: colorPrincipal,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: colorAcento.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: colorAcento),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.directions_car,
                                    color: colorAcento, size: 20),
                                const SizedBox(width: 8),
                                Text(viewModel.distanciaEstimada,
                                    style: const TextStyle(
                                        color: colorAcento,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),
                  const Text('Selecciona tus días disponibles',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(diasDeLaSemana.length, (index) {
                      return FilterChip(
                        label: Text(diasDeLaSemana[index]),
                        selected: viewModel.diasDisponibles.contains(index),
                        onSelected: (bool seleccionado) {
                          context
                              .read<ConductorViewModel>()
                              .toggleDiaDisponibilidad(index);
                        },
                        backgroundColor: Colors.grey.shade200,
                        selectedColor: Colors.orange.shade800,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: viewModel.diasDisponibles.contains(index)
                              ? Colors.white
                              : Colors.black,
                        ),
                        shape: const CircleBorder(),
                      );
                    }),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    child: const Text('Registrar Disponibilidad'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      viewModel.registrarDisponibilidad(context);
                    },
                  ),
                ],
              ),
            );
          },
        ),
        const Positioned(
          top: 40.0,
          right: 16.0,
          child: BotonCambiarRol(),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────
  // PERFIL REAL (con UsuarioView)
  // ───────────────────────────────────────────────
  Widget _buildPerfilUI(BuildContext context) {
    final usuarioVM = context.watch<UsuarioViewModel>();
    final vehiculoVM = context.watch<VehiculoViewModel>();
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil Conductor'),
        backgroundColor: Colors.white,
        foregroundColor: colorPrincipal,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: _futurePerfil,
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || usuarioVM.usuario == null) {
            return const Center(
              child: Text("Error al cargar la información del perfil"),
            );
          }

          final usuario = usuarioVM.usuario!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 50,
                backgroundColor: colorAcento.withOpacity(0.2),
                child: Text(
                  usuario.nombre[0].toUpperCase(),
                  style: TextStyle(fontSize: 45, color: colorAcento),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  "${usuario.nombre} ${usuario.apPaterno}",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorPrincipal,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Center(
                child: Text(
                  usuario.username,
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
              const SizedBox(height: 40),
              const Divider(height: 1),

              // Información personal
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: const Icon(Icons.person, color: colorPrincipal, size: 28),
                  title: const Text(
                    'Información Personal',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  children: [
                    // Cambiar contraseña
                    ListTile(
                      leading: const Icon(Icons.lock, color: Colors.grey),
                      title: const Text("Cambiar contraseña"),
                      onTap: () => _mostrarDialogoCambiarPass(context, usuarioVM),
                    ),

                    // Editar vehículo
                    if (usuarioVM.idConductor != null) ...[
                      ListTile(
                        leading: const Icon(Icons.car_repair),
                        title: const Text("Editar Vehículo"),
                        onTap: () => Navigator.pushNamed(context, "/vehiculo"),
                      ),

                      // Eliminar vehículo
                      if (usuarioVM.idConductor != null)
                        ListTile(
                          leading: const Icon(Icons.delete_forever, color: Colors.red),
                          title: const Text(
                            "Eliminar Vehículo",
                            style: TextStyle(color: Colors.red),
                          ),
                          onTap: () {
                            _confirmarEliminarVehiculo(
                              context,
                              context.read<VehiculoViewModel>(),
                              usuarioVM.idVehiculo, // Puede ser null
                              usuarioVM.idConductor!, // Aquí pasas el conductor
                            );
                          },
                        ),

                    ],
                  ],
                ),
              ),
              const Divider(height: 1),

              // Eliminar cuenta
              ListTile(
                leading:
                const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text("Eliminar Cuenta",
                    style: TextStyle(color: Colors.red)),
                onTap: () => _confirmarEliminar(context, usuarioVM),
              ),
              const Divider(height: 1),
            ],
          );
        },
      ),
    );
  }

  // ───────────────────────────────────────────────
  // BUILD PRINCIPAL
  // ───────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ConductorViewModel>();

    return Scaffold(
      body: viewModel.mostrandoPerfil
          ? _buildPerfilUI(context)
          : _buildMapaUI(context),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Viaje'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Acuerdos'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Ofertas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
        currentIndex: viewModel.selectedBottomNavIndex,
        selectedItemColor: Colors.orange[800],
        onTap: (index) {
          final viewModel = context.read<ConductorViewModel>();

          if (index == 1) {
            // Navegar a Acuerdos
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AcuerdosView()),
            );
          } else if (index == 2) {
            // Navegar a Ofertas
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => OfertaConductorViewModel()..cargarOfertas(),
                  child: const OfertaConductorView(),
                ),
              ),
            );
          } else if (index == 3) {
            // Mostrar Perfil del conductor en el mismo Scaffold
            viewModel.mostrandoPerfil = true;
            viewModel.selectedBottomNavIndex = index;
            viewModel.notifyListeners();
          } else {
            // Volver al mapa (Viaje)
            viewModel.mostrandoPerfil = false;
            viewModel.selectedBottomNavIndex = index;
            viewModel.notifyListeners();
          }
        },
      ),
    );
  }
}