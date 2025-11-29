// lib/vistas/NegociacionView.dart

import 'package:condurciante/modelos/OfertaModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../vistaModelos/OfertaViewModel.dart';

class NegociacionView extends StatefulWidget {
  final OfertaModel oferta; // Recibe el acuerdo que se está negociando

  const NegociacionView({super.key, required this.oferta});

  @override
  State<NegociacionView> createState() => _NegociacionViewState();
}

class _NegociacionViewState extends State<NegociacionView> {
  final TextEditingController _montoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcentoVerde = Color(0xFF549F93);
    const Color colorAcentoNegociar = Color(0xFFB39DDB);
    const Color colorAcentoRojo = Color(0xFFE57373);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Negociación Activa'),
        backgroundColor: Colors.white,
        foregroundColor: colorPrincipal,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Monto Propuesto (Original) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Monto Propuesto:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${widget.oferta.precio.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorAcentoVerde),
                ),
              ],
            ),
            const Divider(height: 32),

            // --- Sugerir Nuevo Monto ---
            const Text(
              'Sugerir Nuevo Monto',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorPrincipal),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _montoController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.attach_money),
                labelText: 'Monto \$MXN',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 24),

            // --- Botones de Acción ---
            Row(
              children: [
                // Botón CANCELAR
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorAcentoRojo,
                      side: const BorderSide(color: colorAcentoRojo),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      // Flujo Alterno 1: Cancelar
                      Navigator.pop(context); // Cierra esta pantalla
                    },
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 16),

                // --- Botón NEGOCIAR ---
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorAcentoNegociar,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () async {
                      final nuevoMonto = double.tryParse(_montoController.text) ?? 0;

                      if (nuevoMonto >= 1) {
                        try {
                          // Llamada al ViewModel
                          await context.read<OfertaViewModel>().negociar(widget.oferta, nuevoMonto);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Negociación enviada. Espera respuesta del comerciante.'),
                              backgroundColor: Colors.blueAccent,
                            ),
                          );

                          Navigator.pop(context); // Cierra la pantalla

                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error al enviar la negociación: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('El monto debe ser mayor o igual a \$1'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text('Negociar'),
                  ),
                )

              ],
            ),
          ],
        ),
      ),
    );
  }
}