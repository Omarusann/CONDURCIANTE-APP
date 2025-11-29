import 'package:condurciante/vistas/OfertaConductorView.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../servicios/api_service.dart';
import '../modelos/OfertaModel.dart';
import '../modelos/ViajeModel.dart';
import '../vistas/VehiculoView.dart';
import 'OfertaConductorViewModel.dart';

class ConductorViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String _errorMessage = "";

  // Propiedades de navegación y perfil
  int _selectedBottomNavIndex = 0;
  bool _mostrandoPerfil = false;

  // Getters públicos
  int get selectedBottomNavIndex => _selectedBottomNavIndex;
  bool get mostrandoPerfil => _mostrandoPerfil;

  // Setters públicos con notifyListeners
  set selectedBottomNavIndex(int value) {
    _selectedBottomNavIndex = value;
    notifyListeners();
  }

  set mostrandoPerfil(bool value) {
    _mostrandoPerfil = value;
    notifyListeners();
  }

  // Marcadores y rutas
  Marker? _inicioMarker;
  Marker? _destinoMarker;
  final Set<Polyline> _polylines = {};
  String _direccionInicio = "";
  String _direccionDestino = "";
  String _duracionEstimada = "";
  String _distanciaEstimada = "";
  final Set<int> _diasDisponibles = {};

  // Getters para UI
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  Marker? get inicioMarker => _inicioMarker;
  Marker? get destinoMarker => _destinoMarker;
  Set<Polyline> get polylines => _polylines;
  String get direccionInicio => _direccionInicio;
  String get direccionDestino => _direccionDestino;
  Set<int> get diasDisponibles => _diasDisponibles;
  String get duracionEstimada => _duracionEstimada;
  String get distanciaEstimada => _distanciaEstimada;

  void toggleDiaDisponibilidad(int diaIndex) {
    if (_diasDisponibles.contains(diaIndex)) {
      _diasDisponibles.remove(diaIndex);
    } else {
      _diasDisponibles.add(diaIndex);
    }
    notifyListeners();
  }
  void updateBottomNavIndex(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  Future<void> registrarDisponibilidad(BuildContext context) async {
    if (_diasDisponibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona al menos un día disponible.")),
      );
      return;
    }

    try {
      const diasLetra = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
      final diasSeleccionados =
      _diasDisponibles.map((i) => diasLetra[i]).toList();

      // Obtener el ID del conductor desde el usuario logueado
      final prefs = await SharedPreferences.getInstance();
      final idConductor = prefs.getInt("id_conductor");

      if (idConductor == null) {
        throw Exception("No se encontró id_conductor en SharedPreferences");
      }

      // 👉 Enviar días al backend
      await _apiService.actualizarDiasDisponibles(idConductor, diasSeleccionados);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Disponibilidad guardada.")),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VehiculoView()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al registrar disponibilidad: $e")),
      );
    }
  }


  Future<void> onMapLongPress(LatLng posicion) async {
    if (_inicioMarker == null) {
      _isLoading = true;
      notifyListeners();
      _inicioMarker = Marker(
        markerId: const MarkerId('inicio'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      );
      _polylines.clear();
      _duracionEstimada = "";
      _distanciaEstimada = "";
      try {
        _direccionInicio = await _apiService.obtenerDireccionDeLatLng(posicion);
      } catch (e) {
        _direccionInicio = "Error al obtener dirección";
      }
      _isLoading = false;
    } else if (_destinoMarker == null) {
      _isLoading = true;
      notifyListeners();
      _destinoMarker = Marker(
        markerId: const MarkerId('destino'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      );
      await _trazarRuta();
      _isLoading = false;
    } else {
      _inicioMarker = null;
      _destinoMarker = null;
      _polylines.clear();
      _direccionInicio = "";
      _direccionDestino = "";
      _duracionEstimada = "";
      _distanciaEstimada = "";
    }
    notifyListeners();
  }

  Future<void> _trazarRuta() async {
    if (_inicioMarker == null || _destinoMarker == null) return;
    _polylines.clear();
    final LatLng origen = _inicioMarker!.position;
    final LatLng destino = _destinoMarker!.position;

    try {
      final directions = await _apiService.obtenerRuta(origen, destino);
      if (directions['routes'] != null && (directions['routes'] as List).isNotEmpty) {
        final route = directions['routes'][0];
        final leg = route['legs'][0];
        _direccionInicio = directions['routes'][0]['legs'][0]['start_address'];
        _direccionDestino = directions['routes'][0]['legs'][0]['end_address'];
        _duracionEstimada = leg['duration']['text'];
        _distanciaEstimada = leg['distance']['text'];
        final String encodedPolyline = directions['routes'][0]['overview_polyline']['points'];
        final List<PointLatLng> points = PolylinePoints().decodePolyline(encodedPolyline);
        final List<LatLng> polylineCoordinates =
        points.map((point) => LatLng(point.latitude, point.longitude)).toList();
        final Polyline polyline = Polyline(
          polylineId: const PolylineId('ruta'),
          color: Colors.blueAccent,
          points: polylineCoordinates,
          width: 5,
        );
        _polylines.add(polyline);
      } else {
        _errorMessage = "No se encontró una ruta entre los puntos.";
      }
    } catch (e) {
      _errorMessage = "No se pudo trazar la ruta: $e";
      debugPrint("Error al trazar ruta: $_errorMessage");
    }
  }


  void onBottomNavTapped(int index) {
    // Si el usuario presiona "Perfil" (índice 4)
    if (index == 4) {
      _mostrandoPerfil = true; // Activamos el interruptor para mostrar el perfil
    } else {
      _mostrandoPerfil = false; // Desactivamos el interruptor para mostrar el mapa
    }

    _selectedBottomNavIndex = index;
    notifyListeners();
/*
    // 🔥 Si presiona el botón "Ofertas" (índice 2), navegamos a AcuerdoView
    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ChangeNotifierProvider(
                create: (_) =>
                OfertaConductorViewModel()
                  ..cargarOfertas(),
                child: const OfertaConductorView(),
              ),
        ),
      );
    }*/
  }
  Future<void> inicializarUbicacion() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Pedimos la ubicación al servicio
      final LatLng? ubicacion = await _apiService.obtenerUbicacionActual();

      // 2. Si la obtuvimos, simulamos un "Long Press" en esa ubicación
      if (ubicacion != null) {
        // Esto pondrá el marcador verde y buscará la dirección automáticamente
        await onMapLongPress(ubicacion);
      }
    } catch (e) {
      debugPrint("No se pudo obtener ubicación inicial: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

}