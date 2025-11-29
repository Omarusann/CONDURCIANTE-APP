// lib/widgets/formulario_viaje_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/ViajeViewModel.dart';
import '../vistas/busqueda_view.dart';
import '../modelos/ViajeModel.dart';

// --- CAMBIO AQUÍ ---
// Convertimos el widget a StatefulWidget para poder manejar el
// estado del TextEditingController y arreglar el bug del cursor.
class FormularioViajeWidget extends StatefulWidget {
  const FormularioViajeWidget({super.key});

  @override
  State<FormularioViajeWidget> createState() => _FormularioViajeWidgetState();
}

class _FormularioViajeWidgetState extends State<FormularioViajeWidget> {
  // Creamos el controller aquí para que persista
  late TextEditingController _notasController;

  @override
  void initState() {
    super.initState();
    // Inicializamos el controller UNA SOLA VEZ con el valor del ViewModel
    _notasController = TextEditingController(
      text: context.read<ViajeViewModel>().nota,
    );
  }

  @override
  void dispose() {
    // Es importante desechar el controller cuando el widget se destruye
    _notasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Usamos 'context.read' para las funciones y 'context.watch' para los valores
    final viewModel = context.watch<ViajeViewModel>();
    final viewModelReader = context.read<ViajeViewModel>();

    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hacer Viaje',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: colorPrincipal,
          ),
        ),
        const SizedBox(height: 20),

        // --- CAMPO DE TEXTO PARA PUNTO DE INICIO ---
        GestureDetector(
          onTap: () async {
            final resultado = await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const BusquedaView()));
            if (resultado != null && resultado is Map<String, dynamic>) {
              viewModelReader.seleccionarDireccion(resultado, esInicio: true);
            }
          },
          child: AbsorbPointer(
            child: TextField(
              readOnly: true,
              controller:
              TextEditingController(text: viewModel.direccionInicio),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.circle_outlined, color: Colors.green),
                labelText: 'Punto Inicio',
                hintText: 'Busca o mantén presionado el mapa',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // --- CAMPO DE TEXTO PARA PUNTO DE DESTINO ---
        GestureDetector(
          onTap: () async {
            final resultado = await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const BusquedaView()));
            if (resultado != null && resultado is Map<String, dynamic>) {
              viewModelReader.seleccionarDireccion(resultado, esInicio: false);
            }
          },
          child: AbsorbPointer(
            child: TextField(
              readOnly: true,
              controller:
              TextEditingController(text: viewModel.direccionDestino),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                labelText: 'Punto Destino',
                hintText: 'Busca o mantén presionado el mapa',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ),

        // ---- TARJETA DE TIEMPO Y DE DISTANCIA ------
        if (viewModel.duracionEstimada.isNotEmpty && viewModel.distanciaEstimada.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Tarjeta de Duración
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: colorPrincipal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colorPrincipal),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer, color: colorPrincipal, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        viewModel.duracionEstimada,
                        style: const TextStyle(
                          color: colorPrincipal,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tarjeta de Distancia
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: colorAcento.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colorAcento),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_car, color: colorAcento, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        viewModel.distanciaEstimada,
                        style: const TextStyle(
                          color: colorAcento,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),

        // --- TIPO DE TRANSPORTE ---
        const Text(
          'Tipo de Transporte',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ToggleButtons(
              children: const [
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Ligero')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Moderado')),
                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Pesado')),
              ],
              isSelected: [
                viewModel.tipoDeTransporte == TipoTransporte.ligero,
                viewModel.tipoDeTransporte == TipoTransporte.moderado,
                viewModel.tipoDeTransporte == TipoTransporte.pesado,
              ],
              onPressed: (index) {
                viewModelReader.setTipoDeTransporte(TipoTransporte.values[index]);
              },
              borderRadius: BorderRadius.circular(10),
              selectedColor: Colors.white,
              color: colorPrincipal,
              fillColor: colorPrincipal,
            ),
          ],
        ),
        // --- BOTÓN DE CONFIRMAR TRANSPORTE  ---
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.center,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorAcento, // Mismo color que el otro botón
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              FocusScope.of(context).unfocus();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tipo de transporte confirmado.'),
                  backgroundColor: colorAcento,
                ),
              );
            },
            child: const Text('Confirmar Transporte'),
          ),
        ),
        const SizedBox(height: 20),

        // --- TIPO DE MERCANCÍA ---
        const Text(
          'Tipo de Mercancía',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownMenu<TipoMercancia>(
          width: MediaQuery.of(context).size.width - 32,
          initialSelection: viewModel.tipoDeMercancia,
          label: const Text('Selecciona el tipo de mercancía'),
          onSelected: (TipoMercancia? tipoSeleccionado) {
            if (tipoSeleccionado != null) {
              viewModelReader.setTipoDeMercancia(tipoSeleccionado);
            }
          },
          dropdownMenuEntries: const [
            DropdownMenuEntry(
                value: TipoMercancia.ligera,
                label: 'Ligera (ropa en bolsas)'),
            DropdownMenuEntry(
                value: TipoMercancia.moderada,
                label: 'Moderada (rejas de fruta o verdura)'),
            DropdownMenuEntry(
                value: TipoMercancia.pesada,
                label: 'Pesada (arpillas o pacas de ropa)'),
          ],
        ),

        // --- CAMBIO AQUÍ: BOTÓN DE CONFIRMAR MERCANCÍA AÑADIDO ---
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.center,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorAcento,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              FocusScope.of(context).unfocus(); // Oculta el teclado
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tipo de mercancía confirmado.'),
                  backgroundColor: colorAcento, // O usa tu colorAcento
                ),
              );
            },
            child: const Text('Confirmar Mercancía'),
          ),
        ),
        const SizedBox(height: 20),

        // --- CAMBIO AQUÍ: TEXTFIELD DE NOTAS ARREGLADO ---
        TextField(
          controller: _notasController, // 1. Usa el controller del State
          onChanged: (value) {
            // 2. Llama al método del ViewModel (no cambia)
            viewModelReader.setNota(value);
          },
          maxLength: 250, // 3. Añade el contador de caracteres
          decoration: const InputDecoration(
            labelText: 'Notas y/o Comentarios',
            hintText: 'Notas y/o Comentarios',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}