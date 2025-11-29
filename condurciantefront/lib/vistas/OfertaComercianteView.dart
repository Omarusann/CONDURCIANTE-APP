import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/OfertaModel.dart';
import '../vistaModelos/OfertaComercianteViewModel.dart';

class OfertaComercianteView extends StatelessWidget {
  const OfertaComercianteView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OfertaComercianteViewModel>();

    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorNaranja = Color(0xFFF98F3C);
    const Color colorAcentoVerde = Color(0xFF549F93);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Ofertas'),
        backgroundColor: Colors.white,
        foregroundColor: colorNaranja,
        elevation: 0,
        centerTitle: true,
      ),
      body: _buildBody(context, viewModel),
    );
  }

  Widget _buildBody(BuildContext context, OfertaComercianteViewModel viewModel) {
    if (viewModel.isLoading) return const Center(child: CircularProgressIndicator());
    if (viewModel.errorMessage.isNotEmpty) return Center(child: Text("Error: ${viewModel.errorMessage}"));
    if (viewModel.ofertas.isEmpty) return const Center(child: Text("No tienes ofertas creadas."));
    final ofertasOrdenadas = [...viewModel.ofertas]
      ..sort((a, b) => b.id_oferta!.compareTo(a.id_oferta!));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.ofertas.length,
      itemBuilder: (context, index) {
        final oferta = ofertasOrdenadas[index];
        return _buildOfertaCard(context, viewModel, oferta);
      },
    );
  }

  Widget _buildOfertaCard(BuildContext context, OfertaComercianteViewModel viewModel, OfertaModel oferta) {
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorNaranja = Color(0xFFF98F3C);
    const Color colorAcentoVerde = Color(0xFF549F93);
    const Color colorAcentoRojo = Color(0xFFE57373);
    const Color colorAzul = Colors.blue;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
            Text(
              oferta.diasPredeterminados.isNotEmpty
                  ? oferta.diasPredeterminados.join(', ')
                  : 'No hay días predeterminados',
              style: const TextStyle(color: Colors.grey),
            ),
            const Divider(height: 24),
            Text('${oferta.viaje.puntoInicio} - ${oferta.viaje.puntoDestino}', style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(
              'Horario: ${oferta.horaInicio.hour}:${oferta.horaInicio.minute.toString().padLeft(2,'0')} - ${oferta.horaFin.hour}:${oferta.horaFin.minute.toString().padLeft(2,'0')}',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (oferta.viaje.nota.isNotEmpty)
                  Chip(label: Text("Nota: ${oferta.viaje.nota}"), backgroundColor: colorNaranja.withOpacity(0.2)),
                const SizedBox(width: 8),
                Chip(label: Text("Mercancia: ${oferta.viaje.tipoMercancia.name}"),backgroundColor: colorNaranja.withOpacity(0.2)),
                Chip(label: Text("Transporte: ${oferta.viaje.tipoTransporte.name}"), backgroundColor: colorNaranja.withOpacity(0.2)),
                Chip(label: Text("Tipo de Vaije: ${oferta.tipoViaje.name}"), backgroundColor: colorNaranja.withOpacity(0.2)),
              ],
            ),
            const SizedBox(height: 16),

            // Botones Editar

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorAcentoRojo, // color del botón
                  ),
                  icon: const Icon(Icons.delete, color: Colors.white),
                  label: const Text('Eliminar Oferta', style: TextStyle(color: Colors.white)),
                  onPressed: () async {
                    final confirmar = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Eliminar oferta'),
                        content: const Text('¿Estás seguro que quieres eliminar esta oferta?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancelar')
                          ),
                          TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Eliminar')
                          ),
                        ],
                      ),
                    );
                    if (confirmar == true) {
                      await viewModel.eliminarOferta(oferta.id_oferta!);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
