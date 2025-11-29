import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/AcuerdoModel.dart';
import '../modelos/RolModel.dart';
import '../vistaModelos/AcuerdosViewModel.dart';
import '../vistaModelos/AlertasComercianteViewModel.dart';
import '../vistaModelos/RolViewModel.dart';
import '../vistaModelos/UsuarioViewModel.dart';

class AcuerdosView extends StatefulWidget {
  const AcuerdosView({super.key});

  @override
  State<AcuerdosView> createState() => _AcuerdosViewState();
}

class _AcuerdosViewState extends State<AcuerdosView> {
  @override
  Widget build(BuildContext context) {
    // 1. Escuchamos cambios en Usuario y Rol
    final rolVM = context.watch<RolViewModel>();
    final usuarioVM = context.watch<UsuarioViewModel>();

    final esConductor = rolVM.rolActual == RolUsuario.conductor;

    // Obtenemos ID con seguridad anti-nulos
    final int usuarioId = esConductor
        ? (usuarioVM.idConductor ?? 0)
        : (usuarioVM.idComerciante ?? 0);

    // Obtenemos instancia de Alertas (sin escuchar cambios)
    final alertasVM = Provider.of<AlertasComercianteViewModel>(context, listen: false);

    return ChangeNotifierProvider(
      create: (_) => AcuerdosViewModel(
        usuarioId: usuarioId,
        esConductor: esConductor,
        alertasVM: alertasVM,
      ),
      child: Consumer<AcuerdosViewModel>(
        builder: (context, vm, _) {

          // --- MAGIA DE SINCRONIZACIÓN ---
          // Si el ViewModel tiene ID 0 pero nosotros ya tenemos un ID real,
          // forzamos la actualización inmediatamente.
          if (vm.usuarioId == 0 && usuarioId != 0) {
            // Usamos microtask para no bloquear el dibujado actual
            Future.microtask(() => vm.actualizarIdYRecargar(usuarioId, esConductor));
          }
          // -------------------------------

          final colorPrincipal = esConductor ? const Color(0xFFF98F3C) : const Color(0xFF04364F);

          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Acuerdos',
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black87),
            ),
            body: _construirCuerpo(vm, usuarioId),
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Viaje'),
                BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Acuerdos'),
                BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Ofertas'),
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
              ],
              currentIndex: 1,
              backgroundColor: Colors.white,
              selectedItemColor: colorPrincipal,
              unselectedItemColor: Colors.grey,
              onTap: (index) {
                if (index != 1) Navigator.pop(context);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _construirCuerpo(AcuerdosViewModel vm, int idReal) {
    // Si aún no tenemos ID real del usuario, mostramos carga diferente
    if (idReal == 0) {
      return const Center(child: CircularProgressIndicator(color: Colors.grey));
    }

    // Si el VM está cargando datos del backend
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.error != null) {
      return Center(child: Text('Error: ${vm.error}', style: const TextStyle(color: Colors.red)));
    }

    if (vm.acuerdos.isEmpty) {
      return const Center(child: Text('No tienes acuerdos activos.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.acuerdos.length,
      itemBuilder: (context, index) {
        return _tarjetaAcuerdo(context, vm.acuerdos[index], vm);
      },
    );
  }

  Widget _tarjetaAcuerdo(BuildContext context, AcuerdoModel acuerdo, AcuerdosViewModel vm) {
    final progreso = (acuerdo.oferta.cantidadViajes > 0)
        ? acuerdo.viajesRealizados / acuerdo.oferta.cantidadViajes
        : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Acuerdo #${acuerdo.idAcuerdo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                  child: Text('\$${acuerdo.oferta.precio}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                ),
              ],
            ),
            const Divider(),
            Text('Transporte: ${acuerdo.oferta.viaje.tipoTransporte.name}'),
            Text('Mercancía: ${acuerdo.oferta.viaje.tipoMercancia.name}'),
            Text('Inicio: ${acuerdo.oferta.viaje.puntoInicio}'),
            Text('Destino: ${acuerdo.oferta.viaje.puntoDestino}'),
            Text('Cantidad De Viajes: ${acuerdo.oferta.cantidadViajes}'),
            Text('Tipo de viaje: ${acuerdo.oferta.tipoViaje}'),
            Text('Notas: ${acuerdo.oferta.viaje.nota}'),







            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Pago: ', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  acuerdo.pago.estadoPago,
                  style: TextStyle(
                    color: acuerdo.pago.estadoPago == 'Pagado' ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: acuerdo.pago.estadoPago == 'Pagado' ? null : () => vm.confirmarPago(acuerdo.idAcuerdo),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Pagar', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => _mostrarDialogoCancelar(context, acuerdo, vm),
                    child: const Text('Cancelar', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progreso.clamp(0.0, 1.0),
              minHeight: 6,
              color: Colors.blue,
              backgroundColor: Colors.grey.shade300,
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDialogoCancelar(BuildContext context, AcuerdoModel acuerdo, AcuerdosViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar Acuerdo'),
        content: const Text('¿Seguro? Se notificará a la otra parte.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('No')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              vm.cancelarAcuerdo(acuerdo.idAcuerdo);
            },
            child: const Text('Sí, Cancelar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}