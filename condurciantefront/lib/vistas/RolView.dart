import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/RolModel.dart';
import '../vistaModelos/RolViewModel.dart';
import '../vistaModelos/UsuarioViewModel.dart';

class RolView extends StatelessWidget {
  const RolView({super.key});

  @override
  Widget build(BuildContext context) {
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/CONDURCIANTE.png',
                  height: 250,
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          'Selecciona un tipo de usuario',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 24),

                        // BOTÓN COMERCIANTE
                        ElevatedButton.icon(
                          icon: const Icon(Icons.store),
                          label: const Text('Comerciante'),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: colorPrincipal,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          onPressed: () async {
                            final rolViewModel = context.read<RolViewModel>();
                            final usuarioVM = context.read<UsuarioViewModel>(); // <-- AGREGADO

                            final bool exito =
                            await rolViewModel.seleccionarRol(
                              RolUsuario.comerciante,
                              usuarioVM,                      // <-- AGREGADO
                            );

                            if (exito && context.mounted) {
                              Navigator.pushReplacementNamed(context, "/viaje");
                            } else if (!exito && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(rolViewModel.errorMessage),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                        ),

                        const SizedBox(height: 16),

                        // BOTÓN CONDUCTOR
                        ElevatedButton.icon(
                          icon: const Icon(Icons.drive_eta),
                          label: const Text('Conductor'),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: colorPrincipal,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          onPressed: () async {
                            final rolViewModel = context.read<RolViewModel>();
                            final usuarioVM = context.read<UsuarioViewModel>(); // <-- AGREGADO

                            final bool exito =
                            await rolViewModel.seleccionarRol(
                              RolUsuario.conductor,
                              usuarioVM,                      // <-- AGREGADO
                            );

                            if (exito && context.mounted) {
                              Navigator.pushReplacementNamed(context, "/conductor");
                            } else if (!exito && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(rolViewModel.errorMessage),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                        ),

                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
