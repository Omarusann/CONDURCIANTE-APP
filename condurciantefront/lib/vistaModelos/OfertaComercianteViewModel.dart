import 'package:flutter/cupertino.dart';
import '../modelos/OfertaModel.dart';
import '../servicios/api_service.dart';

class OfertaComercianteViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final int idComerciante;

  OfertaComercianteViewModel({required this.idComerciante});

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

  //Muestra todas las ofertas creadas por el comerciante, PANTALLA OFERTAS
  Future<void> cargarOfertas() async {
    _isLoading = true;
    _safeNotify();
    try {
      // Traer todas las ofertas
      final todasOfertas = await _apiService.obtenerOfertas();

      //imprimir cada oferta y su idComerciante
      for (var o in todasOfertas) {
        debugPrint('Oferta ${o.id_oferta} tiene comerciante ${o.idComerciante}');
      }
      // Filtrar solo las del comerciante actual
      ofertas = todasOfertas.where((o) => o.idComerciante == idComerciante).toList();
      debugPrint('Ofertas filtradas para comerciante $idComerciante: ${ofertas.map((o) => o.id_oferta)}');

      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Error al cargar ofertas: $e';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  //Elimina la oferta creada por el comerciante SI FUNCIONA
  Future<void> eliminarOferta(int idOferta) async {
    try {
      await _apiService.eliminarOferta(idOferta);
      ofertas.removeWhere((o) => o.id_oferta == idOferta);
      _safeNotify();
    } catch (e) {
      _errorMessage = 'Error al eliminar oferta: $e';
      _safeNotify();
    }
  }
}
