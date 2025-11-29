import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/OfertaModel.dart';
import '../vistaModelos/OfertaConductorViewModel.dart';
import 'NegociacionView.dart';

class OfertaConductorView extends StatefulWidget {
  const OfertaConductorView({super.key});

  @override
  State<OfertaConductorView> createState() => _OfertaConductorViewState();
}

class _OfertaConductorViewState extends State<OfertaConductorView> {
  late OfertaConductorViewModel viewModel;

  @override
  void initState() {
    super.initState();
    // Obtener el ViewModel desde Provider y cargar ofertas UNA sola vez
    viewModel = context.read<OfertaConductorViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.cargarOfertas();
    });
  }

  @override
  Widget build(BuildContext context) {
    viewModel = context.watch<OfertaConductorViewModel>();

    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorNaranja = Color(0xFFF98F3C);
    const Color colorAcentoVerde = Color(0xFF549F93);
    const Color colorAcentoRojo = Color(0xFFE57373);
    const Color colorAcentoNegociar = Color(0xFFB39DDB);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ofertas disponibles'),
        backgroundColor: Colors.white,
        foregroundColor: colorNaranja,
        elevation: 0,
        centerTitle: true,
      ),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(OfertaConductorViewModel viewModel) {
    if (viewModel.isLoading) return const Center(child: CircularProgressIndicator());
    if (viewModel.errorMessage.isNotEmpty) return Center(child: Text("Error: ${viewModel.errorMessage}"));
    if (viewModel.ofertas.isEmpty) return const Center(child: Text("No hay ofertas disponibles."));

    final ofertasOrdenadas = [...viewModel.ofertas]
      ..sort((a, b) => b.id_oferta!.compareTo(a.id_oferta!));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.ofertas.length,
      itemBuilder: (context, index) {
        final oferta = ofertasOrdenadas[index];
        return _buildOfertaCard(context, oferta, viewModel);
      },
    );
  }

  Widget _buildOfertaCard(BuildContext context, OfertaModel oferta, OfertaConductorViewModel viewModel) {
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorNaranja = Color(0xFFF98F3C);
    const Color colorAcentoVerde = Color(0xFF549F93);
    const Color colorAcentoRojo = Color(0xFFE57373);
    const Color colorAcentoNegociar = Color(0xFFB39DDB);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título y precio
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(

                  "Oferta",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorPrincipal),
                ),
                Text(
                  '\$${oferta.precio.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorAcentoVerde),
                ),
              ],
            ),
            Text(oferta.diasPredeterminados.join(', '), style: const TextStyle(color: Colors.grey)),

            const Divider(height: 24),

            // Detalles del viaje
            Text('${oferta.viaje.puntoInicio} - ${oferta.viaje.puntoDestino}', style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(
              'Horario: ${oferta.horaInicio.hour}:${oferta.horaInicio.minute.toString().padLeft(2,'0')} - ${oferta.horaFin.hour}:${oferta.horaFin.minute.toString().padLeft(2,'0')}',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),

            // Tags
            Row(
              children: [
                if (oferta.viaje.nota.isNotEmpty)
                  Chip(label: Text("Nota: ${oferta.viaje.nota}"), backgroundColor: colorNaranja.withOpacity(0.2)),
                const SizedBox(width: 8),
                Chip(label: Text("Mercancia: ${oferta.viaje.tipoMercancia.name}"),backgroundColor: colorNaranja.withOpacity(0.2)),
                Chip(label: Text("Transporte: ${oferta.viaje.tipoTransporte.name}"), backgroundColor: colorNaranja.withOpacity(0.2)),
                Chip(label: Text("Tipo de Viaje: ${oferta.tipoViaje.name}"), backgroundColor: colorNaranja.withOpacity(0.2)),

              ],
            ),
            const SizedBox(height: 16),

            // Botones
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Aceptar
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorAcentoVerde,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    viewModel.aceptarOferta(oferta);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Oferta aceptada!'), backgroundColor: Colors.green),
                    );
                  },
                  child: const Text('Aceptar'),
                ),

                // Negociar
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorAcentoNegociar,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => NegociacionView(oferta: oferta)),
                    );
                  },
                  child: const Text('Negociar'),
                ),

                // Rechazar
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorAcentoRojo,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final bool? confirmarRechazo = await showDialog<bool>(
                      context: context,
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: const Text('Confirmar Rechazo'),
                          content: const Text('¿Estás seguro de rechazar esta oferta?'),
                          actions: <Widget>[
                            TextButton(
                              child: const Text('Cancelar'),
                              onPressed: () => Navigator.of(dialogContext).pop(false),
                            ),
                            TextButton(
                              child: const Text('Rechazar'),
                              onPressed: () => Navigator.of(dialogContext).pop(true),
                            ),
                          ],
                        );
                      },
                    );

                    if (confirmarRechazo == true) {
                      viewModel.rechazarOferta(oferta);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Oferta rechazada'), backgroundColor: Colors.grey),
                      );
                    }
                  },
                  child: const Text('Rechazar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
