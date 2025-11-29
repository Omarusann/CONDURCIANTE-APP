import 'package:flutter/foundation.dart';
import '../modelos/OfertaModel.dart';
import '../servicios/api_service.dart';

class OfertaConductorViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String _errorMessage = '';
  List<OfertaModel> ofertas = [];

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  //Muestra todas las ofertas para que algun conductor acepte una
  Future<void> cargarOfertas() async {
    _isLoading = true;
    _safeNotify();
    try {
      // Obtener solo las ofertas del comerciante logeado
      ofertas = await _apiService.obtenerOfertas();

      // Debug
      for (var oferta in ofertas) {
        print(
            "Oferta cargada: inicio=${oferta.viaje.puntoInicio}, destino=${oferta.viaje.puntoDestino}, tipoMercancia=${oferta.viaje.tipoMercancia}, tipoTransporte=${oferta.viaje.tipoTransporte}");
      }
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Error al cargar ofertas: $e';
      ofertas = [];
      print(_errorMessage);
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }
  //Se rechaza la oferta, por ahora es local
  void rechazarOferta(OfertaModel oferta) {
    debugPrint('Oferta rechazada: ${oferta.id_oferta}');
    ofertas.remove(oferta);
    _safeNotify();
  }

  // Negociar oferta (navegar a pantalla de negociación)
  void negociarOferta(OfertaModel oferta) {
    debugPrint('Negociando oferta: ${oferta.id_oferta}');
  }

  //Aceptar oferta y actualizar lista
  Future<void> aceptarOferta(OfertaModel oferta) async {
    final id = oferta.id_oferta;
    if (id == null) {
      _errorMessage = 'Error: la oferta no tiene ID asignado';
      _safeNotify();
      return;
    }
    _isLoading = true;
    _safeNotify();
    try {
      // 1️⃣ Llamada al backend
      await _apiService.aceptarOferta(id);
      // 2️⃣ Actualizar lista de ofertas
      ofertas = await _apiService.obtenerOfertas();
      _errorMessage = '';
      debugPrint('Oferta aceptada y comerciante notificado');
    } catch (e) {
      _errorMessage = 'Error al aceptar la oferta: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }
}
