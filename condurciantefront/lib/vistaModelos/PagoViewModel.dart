import 'package:flutter/foundation.dart';
import '../modelos/PagoModel.dart';
import '../servicios/api_service.dart';

class PagoViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final int comercianteId; // o comercianteId según quién esté logueado

  PagoViewModel({required this.comercianteId}) {
    obtenerPagos();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<PagoModel> _pagos = [];
  List<PagoModel> get pagos => _pagos;

  String? _error;
  String? get error => _error;

  // 🔹 Obtener todos los pagos de los acuerdos del usuario
  Future<void> obtenerPagos() async {
    _isLoading = true;
    notifyListeners();

    try {
      final acuerdos = await _apiService.obtenerAcuerdos();
      // extraemos los pagos de cada acuerdo
      _pagos = acuerdos.map((a) => a.pago).toList();
      _error = null;
    } catch (e) {
      _error = 'Error al cargar pagos: $e';
      _pagos = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔹 Confirmar pago
  Future<void> confirmarPago(int pagoId) async {
    final index = _pagos.indexWhere((p) => p.idPago == pagoId);
    if (index == -1) return;

    // Optimista: actualizamos la UI antes de la API
    _pagos[index].estadoPago = 'Pagado';
    notifyListeners();

    try {
      await _apiService.confirmarPago(pagoId);
    } catch (e) {
      // revertimos si falla
      _pagos[index].estadoPago = 'Pendiente';
      notifyListeners();
      _error = 'Error al confirmar pago: $e';
    }
  }
}
