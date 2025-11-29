import 'package:condurciante/modelos/VehiculoModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/VehiculoViewModel.dart';
import '../widgets/boton_cambiar_rol.dart';
import '../vistaModelos/UsuarioViewModel.dart';
class VehiculoView extends StatefulWidget {
  const VehiculoView({super.key});

  @override
  State<VehiculoView> createState() => _VehiculoViewState();
}

class _VehiculoViewState extends State<VehiculoView> {
  final TextEditingController _placasController = TextEditingController();
  final TextEditingController _modeloController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();


  TipoVehiculo tipoSeleccionado = TipoVehiculo.carro;

  void mostrar() {
    final viewModel = context.read<VehiculoViewModel>();
    debugPrint("== Mostrando vehículos disponibles ==");
    for (var vehiculo in viewModel.vehiculosDisponibles) {
      debugPrint(
        "Vehículo ID: ${vehiculo.id_vehiculo} | ${vehiculo.placas} → ${vehiculo.tipoVehiculo}",
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vehiculoVM = context.read<VehiculoViewModel>();
      final usuarioVM = context.read<UsuarioViewModel>();

      await vehiculoVM.obtenerVehiculo();

      // ✔️ Si el usuario ya tiene vehículo, llenar campos
      if (usuarioVM.idVehiculo != null && vehiculoVM.vehiculosDisponibles.isNotEmpty) {
        final v = vehiculoVM.vehiculosDisponibles.first;

        _placasController.text = v.placas;
        _modeloController.text = v.modelo;
        _colorController.text = v.color;
        vehiculoVM.setTipoVehiculo(v.tipoVehiculo);
      }

      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color colorPrincipal = Color(0xFF04364F);
    // --- Añadimos el color naranja del mockup ---
    const Color colorNaranja = Color(0xFFF98F3C); // Este es un naranja similar al mockup

    // Leemos el ViewModel
    final vehiculoVM = context.read<VehiculoViewModel>();

    return Scaffold(
      // --- Añadimos un AppBar como en el mockup ---
      appBar: AppBar(
        title: const Text(
          'Registro de Vehículo',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      // --- Envolvemos el body en un Stack ---
      // Esto nos permite poner el botón de "Cambiar Rol" encima
      body: Stack(
        children: [
          // Tu formulario, ahora dentro del Stack
          SingleChildScrollView(
            // --- Añadimos padding al contenedor principal ---
            child: Container(
              padding: const EdgeInsets.all(24.0), // Padding como en el mockup
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Título de la sección ---
                  const Text(
                    'Placas del Vehículo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _placasController,
                    decoration: const InputDecoration(
                      // --- Añadimos hintText ---
                      hintText: 'Ej: ZAC-619-XXX',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // --- Reemplazamos ToggleButtons con DropdownMenu ---
                  const Text(
                    'Tipo de Vehículo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownMenu<TipoVehiculo>(
                    width: MediaQuery.of(context).size.width - 48, // Ancho completo
                    initialSelection: vehiculoVM.tipoDeVehiculo,
                    label: const Text('Selecciona tipo de vehículo'),
                    onSelected: (TipoVehiculo? tipo) {
                      if (tipo != null) {
                        // NO CAMBIAMOS EL NOMBRE DEL MÉTODO
                        vehiculoVM.setTipoVehiculo(tipo);
                      }
                    },
                    // Las opciones del mockup
                    dropdownMenuEntries: const [
                      DropdownMenuEntry(value: TipoVehiculo.carro, label: 'Carro'),
                      DropdownMenuEntry(value: TipoVehiculo.camioneta, label: 'Camioneta'),
                      DropdownMenuEntry(value: TipoVehiculo.camion, label: 'Camión de Carga'),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // --- Título de la sección ---
                  const Text(
                    'Color del Vehículo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _colorController,
                    decoration: const InputDecoration(
                      // --- Añadimos hintText ---
                      hintText: 'Ej: Azul',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // --- Título de la sección ---
                  const Text(
                    'Modelo del Vehículo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _modeloController,
                    decoration: const InputDecoration(
                      // --- Añadimos hintText ---
                      hintText: 'Ej: Silverado',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 40), // Más espacio antes del botón

                  // --- BOTÓN FINAL ---
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      // --- Aplicamos el estilo del mockup ---
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorNaranja,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () async {
                        // --- NO SE CAMBIA NINGUNA LÓGICA ---
                        final placas = _placasController.text;
                        final modelo = _modeloController.text;
                        final color = _colorController.text;
                        final tipoVehiculo = vehiculoVM.tipoDeVehiculo;

                        // --- VALIDACIONES AÑADIDAS ---
                        //VALIDACION DE PLACAS VACIAS
                        if (placas.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Ingresa las placas')),
                          );
                          return;
                        }

                        //  --- VALIDACION COLOR ---
                        if (color.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Por favor, ingresa el color del vehículo.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // ---  VALIDACIÓN DE FORMATO ---
                        // (Ejemplo simple: debe tener al menos 6 caracteres)
                        if (placas.length < 6) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Formato de placas incorrecto.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        //  --- VALIDACION MODELO ---
                        if (modelo.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Por favor, ingresa el modelo del vehículo.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // Si todas las validaciones pasan, continuamos...

                        try {
                          if (vehiculoVM.vehiculoRegistrado) {
                            // ✔️ EDITAR VEHÍCULO EXISTENTE
                            await vehiculoVM.modificarVehiculo(
                              placas: placas,
                              tipoVehiculo: tipoVehiculo,
                              modelo: modelo,
                              color: color,
                              context: context,
                            );
                          } else {
                            // ✔️ CREAR VEHÍCULO NUEVO
                            await vehiculoVM.agregarVehiculo(
                              placas: placas,
                              tipoVehiculo: tipoVehiculo,
                              modelo: modelo,
                              color: color,
                              context: context,
                            );
                          }

                          // Actualizar perfil
                          await context.read<UsuarioViewModel>().obtenerPerfil();
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error inesperado: $e')),
                          );
                        }
                      },
                      child: Text(
                        vehiculoVM.vehiculoRegistrado
                            ? 'Modificar Vehículo'
                            : 'Registrar Vehículo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Añadimos el botón de Cambiar Rol ---
          const Positioned(
            top: 16.0,
            right: 16.0,
            child: BotonCambiarRol(),
          ),
        ],
      ),
    );
  }
}

