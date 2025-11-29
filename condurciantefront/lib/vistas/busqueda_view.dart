import 'package:flutter/material.dart';
import 'dart:async';
import '../servicios/api_service.dart';

class BusquedaView extends StatefulWidget {
  const BusquedaView({super.key});

  @override
  State<BusquedaView> createState() => _BusquedaViewState();
}

class _BusquedaViewState extends State<BusquedaView> {
  // Un controller para manejar el texto del campo de búsqueda.
  final TextEditingController _controller = TextEditingController();
  final ApiService _apiService = ApiService();

  // Lista para guardar las sugerencias de la API (por ahora, vacía).
  List<dynamic> _sugerencias = [];
  Timer? _debounce; // Un temporizador para no llamar a la API en cada letra.

  // initState se llama cuando el widget se crea.
  @override
  void initState() {
    super.initState();
    // Agregamos un "oyente" al controller. Cada vez que el texto cambie,
    // se llamará a la función para obtener nuevas sugerencias.
    _controller.addListener(_onSearchChanged);
  }

  // dispose se llama cuando el widget se destruye.
  // Es importante "limpiar" los controllers para liberar memoria.
  @override
  void dispose() {
    _controller.removeListener(_onSearchChanged);
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // Esta función se activa cada vez que el usuario escribe.
  void _onSearchChanged() {
    // Si el temporizador está activo, lo cancelamos.
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Creamos un nuevo temporizador. La API solo se llamará si el usuario
    // deja de escribir por 500 milisegundos. Esto ahorra llamadas a la API.
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_controller.text.isNotEmpty) {
        _obtenerSugerencias(_controller.text);
      } else {
        setState(() => _sugerencias = []);
      }
    });
  }

  // Función que llama a nuestro ApiService.
  Future<void> _obtenerSugerencias(String input) async {
    try {
      final resultados = await _apiService.buscarLugares(input);
      // Actualizamos el estado con las nuevas sugerencias para que la UI se redibuje.
      setState(() {
        _sugerencias = resultados;
      });
    } catch (e) {
      // Manejo de errores (puedes mostrar un SnackBar, etc.)
      print("Error obteniendo sugerencias: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // El AppBar contendrá nuestro campo de texto para la búsqueda.
        title: TextField(
          controller: _controller,
          // autofocus: true hace que el teclado aparezca automáticamente al abrir la pantalla.
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Busca una dirección...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(color: Colors.black, fontSize: 18),
        ),
      ),
      // El cuerpo de la pantalla mostrará la lista de sugerencias.
      body: ListView.builder(
        itemCount: _sugerencias.length, // Por ahora es 0, así que no mostrará nada.
        itemBuilder: (context, index) {
          final sugerencia = _sugerencias[index];

          return ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(sugerencia['description']), // Mostraremos el texto de la sugerencia
              onTap: () {
                // Cuando el usuario toca una sugerencia:
                // 1. Cerramos esta pantalla de búsqueda.
                // 2. Le devolvemos el resultado a la pantalla anterior (la del mapa).
                Navigator.pop(context, _sugerencias[index].toString());
            },
          );
        },
      ),
    );
  }
}