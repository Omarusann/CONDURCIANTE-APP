import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../vistaModelos/UsuarioViewModel.dart';
import '../vistaModelos/VehiculoViewModel.dart';

class UsuarioView extends StatefulWidget {
  const UsuarioView({super.key});

  @override
  _UsuarioViewState createState() => _UsuarioViewState();
}

class _UsuarioViewState extends State<UsuarioView> {
  Future<void>? _futurePerfil;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final usuarioVM = Provider.of<UsuarioViewModel>(context, listen: false);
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
                    const SnackBar(content: Text("La nueva contraseña no coincide")),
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

  // ───────────────────────────────────────────────
  // UI PRINCIPAL (SEMEJANTE A ViajeView)
  // ───────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final usuarioVM = Provider.of<UsuarioViewModel>(context);
    final vehiculoVM = Provider.of<VehiculoViewModel>(context);

    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Mi Perfil"),
        foregroundColor: colorPrincipal,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      body: FutureBuilder(
        future: _futurePerfil,
        builder: (_, snapshot) {
          if (_futurePerfil == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text("Error al cargar la información del perfil. Intenta nuevamente."),
            );
          }

          if (usuarioVM.usuario == null) {
            return const Center(
              child: Text("Error al cargar la información del perfil. Intenta nuevamente"),
            );
          }

          final usuario = usuarioVM.usuario!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 20),

              // FOTO DE PERFIL
              CircleAvatar(
                radius: 50,
                backgroundColor: colorAcento.withOpacity(0.2),
                child: Text(
                  usuario.nombre[0].toUpperCase(),
                  style: const TextStyle(fontSize: 45, color: colorAcento),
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

              // ───────────────────────────────────────────
              // SECCIÓN INFORMACIÓN PERSONAL
              // ───────────────────────────────────────────
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: const Icon(Icons.person, color: colorPrincipal, size: 28),
                  title: const Text(
                    'Información Personal',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock, color: Colors.grey),
                      title: const Text("Cambiar contraseña"),
                      onTap: () => _mostrarDialogoCambiarPass(context, usuarioVM),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // ───────────────────────────────────────────
              // VEHÍCULO (si es conductor)
              // ───────────────────────────────────────────
              if (usuarioVM.idConductor != null) ...[
                const SizedBox(height: 25),
                const Text(
                  "Vehículo",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorPrincipal),
                ),
                const SizedBox(height: 10),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.delete_forever, color: Colors.red),
                        title: const Text(
                          "Eliminar Vehículo",
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () {
                          _confirmarEliminarVehiculo(context, vehiculoVM, usuarioVM.idVehiculo!, usuarioVM.idConductor!);
                        },
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 25),
              const SizedBox(height: 25),

              // ───────────────────────────────────────────
              // ELIMINAR CUENTA
              // ───────────────────────────────────────────
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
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

  void _confirmarEliminarVehiculo(
      BuildContext context, VehiculoViewModel vm, int? idVehiculo, int idConductor) {
    if (idVehiculo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No se encontró ningún vehículo"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("¿Está seguro de eliminar su vehículo?"),
          content: const Text("Esta acción es irreversible. ¿Desea continuar?"),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final ok = await vm.eliminarVehiculo(idVehiculo, idConductor);

                if (!mounted) return;

                // Mostrar mensaje según resultado
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? "Vehículo eliminado correctamente"
                          : "No se pudo eliminar el vehículo",
                    ),
                    backgroundColor: ok ? Colors.green : Colors.red,
                  ),
                );

                // Cerrar diálogo
                Navigator.pop(context);
              },
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }


}
