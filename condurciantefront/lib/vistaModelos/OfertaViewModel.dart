import 'package:flutter/material.dart';
import '../modelos/ViajeModel.dart';
import '../modelos/OfertaModel.dart';
import '../servicios/api_service.dart';

class OfertaViewModel extends ChangeNotifier {
  // 🔹 Dependencia del usuario
  int _idComerciante; // Se recibe desde el UsuarioViewModel
  int get idComerciante => _idComerciante;

  set idComerciante(int value) {
    _idComerciante = value;
    notifyListeners();
  }

  OfertaViewModel({required int idComerciante})
      : _idComerciante = idComerciante;

  // Campos internos
  ViajeModel? _viajeSeleccionado;
  TipoDeViaje? _tipoDeViajeSeleccionado;
  int _cantidadViajes = 1;
  final Set<DateTime> _diasSeleccionados = {};
  final Set<String> _diasSemanaSeleccionados = {};
  final Set<String> _diasPredeterminadosSeleccionados = {};
  final ApiService _apiService = ApiService();
  DateTime _horaInicio = DateTime.now();
  DateTime _horaFin = DateTime.now().add(Duration(hours: 4));
  double _precio = 0.0;
  String _disponibles = "0";
  List<OfertaModel> ofertas = [];
  String errorMessage = '';
  bool _isLoading = false;

  // 🔹 Oferta actual
  late OfertaModel ofertaActual;

  // Getters
  bool get isLoading => _isLoading;
  TipoDeViaje? get tipoDeViajeSeleccionado => _tipoDeViajeSeleccionado;
  int get cantidadViajes => _cantidadViajes;
  Set<DateTime> get diasSeleccionados => _diasSeleccionados;
  Set<String> get diasPredeterminadosSeleccionados => _diasPredeterminadosSeleccionados;
  Set<String> get diasSemanaSeleccionados => _diasSemanaSeleccionados;
  ViajeModel? get viajeSeleccionado => _viajeSeleccionado;
  DateTime get horaInicio => _horaInicio;
  DateTime get horaFin => _horaFin;
  double get precio => _precio;
  String get disponibles => _disponibles;

  // Setters
  void setViajeSeleccionado(ViajeModel viaje) {
    _viajeSeleccionado = viaje;
    notifyListeners();
  }

  void agregarDia(DateTime dia) {
    _diasSeleccionados.add(dia);
    notifyListeners();
  }

  void quitarDia(DateTime dia) {
    _diasSeleccionados.remove(dia);
    notifyListeners();
  }

  void setHoraInicio(DateTime hora) {
    _horaInicio = hora;
    notifyListeners();
  }

  void setHoraFin(DateTime hora) {
    _horaFin = hora;
    notifyListeners();
  }

  void setPrecio(double valor) {
    _precio = valor;
    notifyListeners();
  }

  void setDisponibles(String valor) {
    _disponibles = valor;
    notifyListeners();
  }

  void seleccionarTipoDeViaje(int index) {
    _tipoDeViajeSeleccionado = TipoDeViaje.values[index];
    notifyListeners();
  }

  void incrementarViajes() {
    _cantidadViajes++;
    notifyListeners();
  }

  void decrementarViajes() {
    if (_cantidadViajes > 1) {
      _cantidadViajes--;
      notifyListeners();
    }
  }

  void toggleDiaPredeterminado(String diaRango) {
    if (_diasPredeterminadosSeleccionados.contains(diaRango)) {
      _diasPredeterminadosSeleccionados.remove(diaRango);
    } else {
      _diasPredeterminadosSeleccionados.add(diaRango);
    }
    notifyListeners();
  }

  void confirmarDiasPredeterminados() {
    debugPrint("Días predeterminados confirmados: $_diasPredeterminadosSeleccionados");
    debugPrint("Días de la semana confirmados: $_diasSemanaSeleccionados");
  }

  // Convertir tipo de viaje
  TipoDeViaje _convertirTipo(TipoDeViaje tipo) {
    switch (tipo) {
      case TipoDeViaje.ida:
        return TipoDeViaje.ida;
      case TipoDeViaje.vuelta:
        return TipoDeViaje.vuelta;
      case TipoDeViaje.idaYVuelta:
        return TipoDeViaje.idaYVuelta;
    }
  }

  // Generar la oferta lista para enviar al backend
  OfertaModel generarOferta() {
    if (_viajeSeleccionado == null || _tipoDeViajeSeleccionado == null) {
      throw Exception("Viaje o tipo de viaje no seleccionado");
    }

    List<String> diasPredeterminadosFinal = [];
    if (_diasSeleccionados.isEmpty) {
      diasPredeterminadosFinal = _diasPredeterminadosSeleccionados.isNotEmpty
          ? _diasPredeterminadosSeleccionados.toList()
          : ['lunes-miercoles', 'martes-jueves', 'viernes-domingo'];
    }

    ofertaActual = OfertaModel(
      id_oferta: null,
      viaje: _viajeSeleccionado!,
      dias: _diasSeleccionados.toList(),
      cantidadViajes: _cantidadViajes,
      tipoViaje: _convertirTipo(_tipoDeViajeSeleccionado!),
      diasPredeterminados: diasPredeterminadosFinal,
      precio: _precio,
      horaInicio: _horaInicio,
      horaFin: _horaFin,
      disponibles: _disponibles,
      idViaje: _viajeSeleccionado?.idViaje ?? 0,
      idComerciante: idComerciante, // Ahora viene del UsuarioViewModel
    );

    return ofertaActual;
  }

  // Crear oferta y enviarla al API
  Future<void> crearOferta() async {
    try {
      _isLoading = true;
      notifyListeners();

      final oferta = generarOferta();
      await _apiService.agregarOferta(oferta);

      errorMessage = '';
    } catch (e) {
      errorMessage = 'Error al crear la oferta: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Crear oferta usando un viaje específico (opcional)
  Future<OfertaModel> crearOfertaConViaje({required ViajeModel viaje}) async {
    if (_tipoDeViajeSeleccionado == null) {
      throw Exception("Debes seleccionar tipo de viaje");
    }
    if (_diasSeleccionados.isEmpty) {
      throw Exception("Debes seleccionar al menos una fecha");
    }

    final oferta = OfertaModel(
      id_oferta: null,
      viaje: viaje,
      dias: _diasSeleccionados.toList(),
      cantidadViajes: _cantidadViajes,
      tipoViaje: _convertirTipo(_tipoDeViajeSeleccionado!),
      diasPredeterminados: _diasPredeterminadosSeleccionados.isNotEmpty
          ? _diasPredeterminadosSeleccionados.toList()
          : ['lunes-miercoles', 'martes-jueves', 'viernes-domingo'],
      precio: _precio,
      horaInicio: _horaInicio,
      horaFin: _horaFin,
      disponibles: _disponibles,
      idViaje: viaje.idViaje ?? 0,
      idComerciante: idComerciante,
    );

    return oferta;
  }


// Crear oferta usando un viaje específico (opcional)
  Future<void> aceptarOferta(OfertaModel oferta) async {
    final id = oferta.id_oferta;
    if (id == null) {
      throw Exception("La oferta no tiene id asignado");
    }
    await _apiService.aceptarOferta(id);
  }

  // negociacion para cambiar el precio
  Future<void> negociar(OfertaModel oferta, double nuevoPrecio) async {
    final id = oferta.id_oferta;
    if (id == null) {
      throw Exception("La oferta no tiene id asignado");
    }
    try {
      _isLoading = true;
      notifyListeners();
      // Llamada al API para actualizar el precio
      await _apiService.negociarOferta(id, nuevoPrecio);
      // Actualiza localmente el precio de la oferta
      oferta.precio = nuevoPrecio;
      notifyListeners();
    } catch (e) {
      throw Exception("No se pudo enviar la negociación: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
