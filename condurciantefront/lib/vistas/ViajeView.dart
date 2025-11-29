// lib/vistas/ViajeView.dart

import 'package:condurciante/vistaModelos/AcuerdosViewModel.dart';
import 'package:condurciante/vistas/AcuerdosView.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../modelos/RolModel.dart';
import '../modelos/ViajeModel.dart';
import '../vistaModelos/AlertasComercianteViewModel.dart';
import '../vistaModelos/RolViewModel.dart';
import '../vistaModelos/UsuarioViewModel.dart';
import '../vistaModelos/ViajeViewModel.dart';
import '../vistaModelos/OfertaViewModel.dart';
import '../widgets/boton_cambiar_rol.dart';
import '../widgets/formulario_viaje_widget.dart';
import '../widgets/formulario_oferta_widget.dart';
import '../vistas/UsuarioView.dart';

// --- COMENTADOS PORQUE LOS ARCHIVOS NO EXISTEN ---
// import 'login_view.dart';
import 'OfertaComercianteView.dart';
import '../vistaModelos/OfertaComercianteViewModel.dart';
import 'AlertasComercianteView.dart';

class ViajeView extends StatefulWidget {
  const ViajeView({super.key});

  @override
  State<ViajeView> createState() => _ViajeViewState();
}

class _ViajeViewState extends State<ViajeView> {
  bool _mostrandoPerfil = false;

  static final LatLngBounds zacatecasBounds = LatLngBounds(
    southwest: const LatLng(22.7000, -102.6500),
    northeast: const LatLng(22.8500, -102.5000),
  );
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(22.774916, -102.586899),
    zoom: 13,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ViajeViewModel>().obtenerViajes();
      context.read<ViajeViewModel>().inicializarUbicacion();
    });
  }

  // --- WIDGET DEL PERFIL DEL COMERCIANTE ---
  Widget _buildPerfilUI(BuildContext context) {
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil Comerciante'),
        backgroundColor: Colors.white,
        foregroundColor: colorPrincipal,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundColor: colorAcento.withOpacity(0.2),
            child: Icon(Icons.person, size: 60, color: colorAcento),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              "[Nombre]",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorPrincipal),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey),
                SizedBox(width: 4),
                Text("Ubicación", style: TextStyle(fontSize: 16, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 40),

          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: const Icon(Icons.person, color: colorPrincipal, size: 28),
              title: const Text('Información Personal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              children: [
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.grey),
                  title: const Text('Cambiar Contraseña'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Opción de cambiar contraseña seleccionada"))
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 70, endIndent: 16),

          ListTile(
            leading: const Icon(Icons.delete, color: colorPrincipal, size: 28),
            title: const Text('Eliminar Cuenta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Confirmación"),
                  content: const Text("¿Está seguro de eliminar su cuenta?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("Cancelar"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        // --- COMENTADO: NAVEGACIÓN A LOGIN ---
                        /*
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginView()),
                              (route) => false,
                        );
                        */
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Cuenta eliminada exitosamente (Simulado)")),
                        );
                      },
                      child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(height: 1, indent: 70, endIndent: 16),
        ],
      ),
    );
  }

  Widget _buildMapaUI(BuildContext context, ViajeViewModel viewModel, Set<Marker> markers) {
    const Color colorPrincipal = Color(0xFF04364F);
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: _initialCameraPosition,
          cameraTargetBounds: CameraTargetBounds(zacatecasBounds),
          minMaxZoomPreference: const MinMaxZoomPreference(12, 16),
          myLocationButtonEnabled: false,
          onLongPress: viewModel.onMapLongPress,
          markers: markers,
          polylines: viewModel.polylines,
        ),
        DraggableScrollableSheet(
          initialChildSize: 0.4,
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
                  Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12)))),
                  const SizedBox(height: 16),
                  const FormularioViajeWidget(),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                  const FormularioOfertaWidget(),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      child: const Text('Publicar Viaje + Oferta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrincipal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () async {
                        final viajeViewModel = context.read<ViajeViewModel>();
                        final ofertaViewModel = context.read<OfertaViewModel>();

                        if (viajeViewModel.inicioMarker == null || viajeViewModel.destinoMarker == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Debes seleccionar puntos de inicio y destino.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        if (ofertaViewModel.precio <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Debes ingresar un precio válido.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        final bool? confirmar = await showDialog<bool>(
                          context: context,
                          builder: (BuildContext dialogContext) {
                            return AlertDialog(
                              title: const Text('Confirmar Oferta'),
                              content: const Text('¿Desea confirmar los datos para publicar esta oferta?'),
                              actions: <Widget>[
                                TextButton(
                                  child: const Text('Cancelar'),
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop(false);
                                  },
                                ),
                                TextButton(
                                  child: const Text('Confirmar'),
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop(true);
                                  },
                                ),
                              ],
                            );
                          },
                        );
                        if (confirmar == true) {
                          try {
                            await viajeViewModel.hacerViaje(context: context);
                            if (viajeViewModel.errorMessage.isNotEmpty) return;
                            final viajeCreado = viajeViewModel.viajesDisponibles.last;
                            ofertaViewModel.setViajeSeleccionado(viajeCreado);
                            await ofertaViewModel.crearOferta();
                            if (ofertaViewModel.errorMessage.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('El viaje y su oferta se han enviado correctamente'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(ofertaViewModel.errorMessage)),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error inesperado: $e')),
                            );
                          }
                        }
                      },
                    ),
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

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ViajeViewModel>();
    final Set<Marker> markers = {
      if (viewModel.inicioMarker != null) viewModel.inicioMarker!,
      if (viewModel.destinoMarker != null) viewModel.destinoMarker!,
    };
    const Color colorPrincipal = Color(0xFF04364F);

    return Scaffold(
      body: _mostrandoPerfil
          ? _buildPerfilUI(context)
          : _buildMapaUI(context, viewModel, markers),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Viaje'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Acuerdos'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Ofertas'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alertas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
        currentIndex: viewModel.selectedBottomNavIndex,
        backgroundColor: colorPrincipal,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white.withOpacity(0.6),
        onTap: (index) {
          // No necesitamos leer el usuario aquí arriba, cada vista se encarga.

          if (index == 1) {
            // ✅ CORRECCIÓN: NAVEGACIÓN LIMPIA
            // AcuerdosView ya sabe buscar el usuario, el rol y las alertas solita.
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AcuerdosView()),
            );
            return;
          }

          if (index == 2) {
            // Ofertas: Si esta vista NO la hemos modificado, déjala así.
            // Pero idealmente debería ser igual de simple que la de arriba.
            final usuarioVM = Provider.of<UsuarioViewModel>(context, listen: false);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => OfertaComercianteViewModel(idComerciante: usuarioVM.idComerciante ?? 0)..cargarOfertas(),
                  child: const OfertaComercianteView(),
                ),
              ),
            );
            return;
          }

          if (index == 3) {
            // Alertas: Igual, si funciona déjala, pero podrías simplificarla luego.
            final usuarioVM = Provider.of<UsuarioViewModel>(context, listen: false);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => AlertasComercianteViewModel(comercianteId: usuarioVM.idComerciante ?? 0)..obtenerAlertas(),
                  child: const AlertasComercianteView(),
                ),
              ),
            );
            return;
          }

          if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => UsuarioView()),
            );
            return;
          }
        },
      ),
    );
  }
}
