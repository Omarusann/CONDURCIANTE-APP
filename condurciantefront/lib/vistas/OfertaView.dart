import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/ViajeModel.dart';
import '../vistaModelos/OfertaViewModel.dart' hide TipoDeViaje;
import '../vistaModelos/ViajeViewModel.dart';
import '../vistaModelos/UsuarioViewModel.dart';
class OfertaView extends StatelessWidget {
  final List<String> diasPredeterminadosOpciones = [
    'lunes-miercoles',
    'martes-jueves',
    'viernes-domingo'
  ];
  OfertaView({super.key});

  @override
  Widget build(BuildContext context) {
    final ofertaVM = context.watch<OfertaViewModel>();
    final viajeVM = context.read<ViajeViewModel>();
    final usuarioVM = context.read<UsuarioViewModel>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tipo de Viaje', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ToggleButtons(
            children: const [
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Ida')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Vuelta')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Ida y Vuelta')),
            ],
            isSelected: [
              ofertaVM.tipoDeViajeSeleccionado == TipoDeViaje.ida,
              ofertaVM.tipoDeViajeSeleccionado == TipoDeViaje.vuelta,
              ofertaVM.tipoDeViajeSeleccionado == TipoDeViaje.idaYVuelta,
            ],
            onPressed: (index) => ofertaVM.seleccionarTipoDeViaje(index),
            borderRadius: BorderRadius.circular(10),
            selectedColor: Colors.white,
            selectedBorderColor: Colors.blue[700],
            fillColor: Colors.blue[500],
            color: Colors.blue[500],
          ),
          const SizedBox(height: 20),

          const Text('Cantidad de Viajes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: ofertaVM.decrementarViajes),
              Text('${ofertaVM.cantidadViajes}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: ofertaVM.incrementarViajes),
            ],
          ),
          const SizedBox(height: 20),

          const Text('Días Seleccionados', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: List.generate(30, (index) {
              final dia = DateTime.now().add(Duration(days: index));
              final seleccionado = ofertaVM.diasSeleccionados.contains(dia);
              return FilterChip(
                label: Text('${dia.day}/${dia.month}'),
                selected: seleccionado,
                onSelected: (_) {
                  if (seleccionado) {
                    ofertaVM.diasSeleccionados.remove(dia);
                  } else {
                    ofertaVM.diasSeleccionados.add(dia);
                  }
                  ofertaVM.notifyListeners();
                },
                selectedColor: Colors.blue.shade700,
                backgroundColor: Colors.grey.shade200,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(color: seleccionado ? Colors.white : Colors.black),
                shape: const StadiumBorder(),
              );
            }),
          ),
          const SizedBox(height: 20),

          // --- Precio ---
          TextField(
            decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (val) => ofertaVM.setPrecio(double.tryParse(val) ?? 0.0),
          ),
          const SizedBox(height: 20),

          // --- Disponibles ---
          TextField(
            decoration: const InputDecoration(labelText: 'Ofertas disponibles', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (val) => ofertaVM.setDisponibles(val),
          ),
          const SizedBox(height: 20),

          // --- Dias Predeterminados ---
          const Text('Días Predeterminados', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: diasPredeterminadosOpciones.map((dia) {
              final seleccionado = ofertaVM.diasPredeterminadosSeleccionados.contains(dia);
              return FilterChip(
                label: Text(dia),
                selected: seleccionado,
                onSelected: (_) => ofertaVM.toggleDiaPredeterminado(dia),
                selectedColor: Colors.blue.shade700,
                backgroundColor: Colors.grey.shade200,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(color: seleccionado ? Colors.white : Colors.black),
                shape: const StadiumBorder(),
              );
            }).toList(),
          ),
          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  // --- Crear el viaje primero ---
                  await viajeVM.hacerViaje(
                    context: context,
                  );

                  if (viajeVM.errorMessage.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(viajeVM.errorMessage)));
                    return;
                  }

                  // --- Tomamos el viaje recién creado ---
                  final viajeCreado = viajeVM.viajesDisponibles.last;
                  ofertaVM.setViajeSeleccionado(viajeCreado);

                  // --- Crear oferta con el viaje ---
                  await ofertaVM.crearOferta();
                  if (ofertaVM.errorMessage.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Oferta creada exitosamente')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(ofertaVM.errorMessage)),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error inesperado: $e')),
                  );
                }
              },
              child: const Text('Hacer Oferta'),
            ),
          ),
        ],
      ),
    );
  }
}

class BotonHacerOferta extends StatelessWidget {
  const BotonHacerOferta({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            child: const Text('Hacer Oferta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: () async {
              final viajeViewModel = Provider.of<ViajeViewModel>(context, listen: false);
              final ofertaViewModel = Provider.of<OfertaViewModel>(context, listen: false);

              // Validar que exista al menos un viaje creado
              if (viajeViewModel.viajesDisponibles.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Primero debes publicar un viaje antes de hacer una oferta.'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                // Tomamos el último viaje publicado
                final viajeCreado = viajeViewModel.viajesDisponibles.last;
                ofertaViewModel.setViajeSeleccionado(viajeCreado);

                // Creamos la oferta
                await ofertaViewModel.crearOferta();

                if (ofertaViewModel.errorMessage.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Oferta creada exitosamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ofertaViewModel.errorMessage),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error inesperado: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
