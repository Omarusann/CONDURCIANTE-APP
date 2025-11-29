// lib/vistaModelos/viaje_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../servicios/api_service.dart';
import '../modelos/ViajeModel.dart';

class ViajeViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // --- ESTADO GENERAL ---
  bool _isLoading = false;
  String _errorMessage = "";
  int _selectedBottomNavIndex = 0;
  ViajeModel? viaje;
  List<ViajeModel> viajesDisponibles = [];
  Marker? _inicioMarker;
  Marker? _destinoMarker;
  final Set<Polyline> _polylines = {};
  String _direccionInicio = "";
  String _direccionDestino = "";
  TipoDeViaje _tipoDeViajeSeleccionado = TipoDeViaje.ida;
  TipoTransporte _tipoDeTransporte = TipoTransporte.ligero;
  TipoMercancia _tipoDeMercancia = TipoMercancia.ligera;
  String _nota = "";
  String _duracionEstimada = "";
  String _distanciaEstimada = "";

  // --- GETTERS ---
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  Marker? get inicioMarker => _inicioMarker;
  Marker? get destinoMarker => _destinoMarker;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;
  Set<Polyline> get polylines => _polylines;
  String get direccionInicio => _direccionInicio;
  String get direccionDestino => _direccionDestino;
  TipoDeViaje get tipoDeViajeSeleccionado => _tipoDeViajeSeleccionado;
  TipoTransporte get tipoDeTransporte => _tipoDeTransporte;
  TipoMercancia get tipoDeMercancia => _tipoDeMercancia;
  String get nota => _nota;
  String get duracionEstimada => _duracionEstimada;
  String get distanciaEstimada => _distanciaEstimada;


  void setTipoDeTransporte(TipoTransporte tipo) {
    _tipoDeTransporte = tipo;
    notifyListeners();
  }
  void setTipoDeMercancia(TipoMercancia tipo) {
    _tipoDeMercancia = tipo;
    notifyListeners();
  }
  void setNota(String value) {
    _nota = value;
    notifyListeners();
  }

  // --- MÉTODOS PRINCIPALES ---
  // --- CREAR VIAJE ---
  Future<void> hacerViaje({
    required BuildContext context,
  }) async {
    if (_inicioMarker == null || _destinoMarker == null) {
      _errorMessage = "Debes seleccionar puntos de inicio y destino.";
      notifyListeners();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      //crear el viaje

      final nuevoViaje = ViajeModel(
        idViaje: 0,
        tipoTransporte: TipoTransporte.ligero,
        puntoInicio: _direccionInicio,
        puntoDestino: _direccionDestino,
        tipoMercancia: TipoMercancia.ligera,
        nota: _nota.isEmpty ? "Sin Notas": _nota,
      );
      // Asignar correctamente los tipos usando los métodos del modelo
      nuevoViaje.agregarTipoTransporte(_tipoDeTransporte);
      nuevoViaje.agregarTipoMercancia(_tipoDeMercancia);
      nuevoViaje.agregarNota(_nota);

      debugPrint("Enviando viaje al backend: ${nuevoViaje.toJson()}");
      // Llamada al backend
      final viajeCreadoJson = await _apiService.agregarViaje(nuevoViaje);
      // Construir el modelo con el ID asignado por el backend
      final viajeCreado = ViajeModel.fromJson(viajeCreadoJson);

      // Agregar a la lista de viajes disponibles
      viajesDisponibles.add(viajeCreado);
      _errorMessage = "";

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Viaje creado exitosamente"),
            backgroundColor: Colors.green,
          ),
        );
      }
      //Prueba
      //debugPrint("Viaje creado con ID: ${viajeCreado.idViaje}");
    } catch (e) {
      _errorMessage = "Error al crear el viaje: $e";
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      }

      debugPrint(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> modificarViaje({
    required BuildContext context,
  }) async {
    if (viaje == null) {
      _errorMessage = "No hay viaje seleccionado para modificar.";
      notifyListeners();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorMessage), backgroundColor: Colors.red),
        );
      }
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      // Actualizamos el viaje existente usando los setters del modelo
      viaje!.agregarTipoTransporte(_tipoDeTransporte);
      viaje!.agregarTipoMercancia(_tipoDeMercancia);
      // Opcional: actualizar puntos si quieres permitir cambios
      viaje!.agregarPuntoInicio(_direccionInicio);
      viaje!.agregarPuntoDestino(_direccionDestino);

      debugPrint("Enviando viaje modificado al backend: ${viaje!.toJson()}");

      // Llamada al backend para modificar el viaje
      final viajeModificadoJson = await _apiService.modificarViaje(viaje!);
      final viajeActualizado = ViajeModel.fromJson(viajeModificadoJson);

      // Reemplazar el viaje en la lista de viajes disponibles
      final index = viajesDisponibles.indexWhere((v) => v.idViaje == viajeActualizado.idViaje);
      if (index != -1) {
        viajesDisponibles[index] = viajeActualizado;
      }

      _errorMessage = "";

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Viaje modificado exitosamente)"),
            backgroundColor: Colors.green,
          ),
        );
      }
      debugPrint("Viaje modificado con ID: ${viajeActualizado.idViaje}");
    } catch (e) {
      _errorMessage = "Error al modificar el viaje: $e";
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorMessage), backgroundColor: Colors.red),
        );
      }
      debugPrint(_errorMessage);
    }
    _isLoading = false;
    notifyListeners();
  }
  Future<void> obtenerViajes() async {
    _isLoading = true;
    _errorMessage = "";
    notifyListeners();
    try {
      viajesDisponibles = await _apiService.obtenerViajes();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint("Error al obtener viajes: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> onMapLongPress(LatLng posicion) async {
    _isLoading = true;
    notifyListeners();

    if (_inicioMarker == null) {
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
    } else if (_destinoMarker == null) {
      _destinoMarker = Marker(
        markerId: const MarkerId('destino'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      );
      await _trazarRuta();
    } else {
      _inicioMarker = null;
      _destinoMarker = null;
      _polylines.clear();
      _direccionInicio = "";
      _direccionDestino = "";
      _duracionEstimada = "";
      _distanciaEstimada = "";
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _trazarRuta() async {
    if (_inicioMarker == null || _destinoMarker == null) return;
    _polylines.clear();

    final origen = _inicioMarker!.position;
    final destino = _destinoMarker!.position;

    try {
      final directions = await _apiService.obtenerRuta(origen, destino);

      if (directions['routes'] != null &&
          (directions['routes'] as List).isNotEmpty) {
        final route = directions['routes'][0];
        final leg = route['legs'][0];
        _direccionInicio = directions['routes'][0]['legs'][0]['start_address'];
        _direccionDestino = directions['routes'][0]['legs'][0]['end_address'];
        _duracionEstimada = leg['duration']['text']; // Ej: "15 min"
        _distanciaEstimada = leg['distance']['text']; // Ej: "4.5 km"

        final String encodedPolyline = directions['routes'][0]['overview_polyline']['points'];
        final List<PointLatLng> points = PolylinePoints().decodePolyline(
            encodedPolyline);
        final List<LatLng> polylineCoordinates = points.map((p) =>
            LatLng(p.latitude, p.longitude)).toList();

        _polylines.add(Polyline(
          polylineId: const PolylineId('ruta'),
          color: Colors.blueAccent,
          points: polylineCoordinates,
          width: 5,
        ));
      } else {
        _errorMessage = "No se encontró una ruta entre los puntos.";
      }
    } catch (e) {
      _errorMessage = "No se pudo trazar la ruta: $e";
      debugPrint("Error al trazar ruta: $_errorMessage");
    }
  }

  void onBottomNavTapped(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  // --- MÉTODOS DE DIRECCIÓN ---
  Future<void> seleccionarDireccion(Map<String, dynamic> sugerencia,
      {required bool esInicio}) async {
    final placeId = sugerencia['place_id'];

    try {
      final detalles = await _apiService.obtenerDetallesLugar(placeId);
      final lat = detalles['geometry']['location']['lat'];
      final lng = detalles['geometry']['location']['lng'];
      final posicion = LatLng(lat, lng);
      final direccion = detalles['formatted_address'];

      if (esInicio) {
        _direccionInicio = direccion;
        _inicioMarker = Marker(
          markerId: const MarkerId('inicio'),
          position: posicion,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueGreen),
        );
      } else {
        _direccionDestino = direccion;
        _destinoMarker = Marker(
          markerId: const MarkerId('destino'),
          position: posicion,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        );
      }

      if (_inicioMarker != null && _destinoMarker != null) {
        await _trazarRuta();
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = "No se pudieron obtener los detalles del lugar: $e";
      notifyListeners();
    }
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