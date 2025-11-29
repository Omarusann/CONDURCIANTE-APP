
import 'package:condurciante/vistaModelos/AlertasComercianteViewModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/RolViewModel.dart';
import '../modelos/RolModel.dart';


class AlertasComercianteView extends StatefulWidget {
  const AlertasComercianteView({super.key});

  @override
  State<AlertasComercianteView> createState() => _AlertasComercianteState();
}

class _AlertasComercianteState extends State<AlertasComercianteView> {

  @override
  void initState() {
    super.initState();
    // Llamamos al backend (simulado o real) al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlertasComercianteViewModel>().obtenerAlertas();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Colores de tu marca
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorNaranja = Color(0xFFF98F3C);
    const Color colorFondo = Color(0xFFF5F5F5); // Gris muy suave para el fondo

    // Determinamos el rol para el color de la barra
    final rolViewModel = context.watch<RolViewModel>();
    final bool esConductor = rolViewModel.rolActual == RolUsuario.conductor;
    final Color colorBarra = esConductor ? colorNaranja : colorPrincipal;

    return Scaffold(
      backgroundColor: colorFondo,
      appBar: AppBar(
        title: const Text(
          'Alertas',
          style: TextStyle(fontWeight: FontWeight.bold, color: colorPrincipal),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false, // Título a la izquierda como en el mockup
        automaticallyImplyLeading: false, // Sin flecha de atrás
        iconTheme: IconThemeData(color: colorPrincipal),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<AlertasComercianteViewModel>(
          builder: (_, alertasVM, __) {
            if (alertasVM.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (alertasVM.alertas.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off_outlined, size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 10),
                    Text(
                      'No tienes alertas nuevas',
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: alertasVM.alertas.length,
              itemBuilder: (_, index) {
                final alerta = alertasVM.alertas[index];
                return Card(
                  elevation: 2, // Sombra suave
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ícono naranja (simulando el carrito del mockup)
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.local_shipping_outlined, // O Icons.notifications
                            color: Color(0xFFF98F3C), // Naranja
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Texto de la alerta
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alerta.mensaje,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[800],
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Fecha pequeña
                              Text(
                                alerta.creadoEn.toLocal().toString().split('.')[0],
                                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}