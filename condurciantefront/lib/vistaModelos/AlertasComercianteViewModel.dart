import 'package:flutter/cupertino.dart';

import '../modelos/AlertaModel.dart';
import '../servicios/api_service.dart';

import 'package:flutter/foundation.dart';
class AlertasComercianteViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final int comercianteId;

  AlertasComercianteViewModel({required this.comercianteId});

  bool _isLoading = false;
  List<AlertaModel> alertas = [];

  bool get isLoading => _isLoading;

  Future<void> obtenerAlertas() async {
    _isLoading = true;
    notifyListeners();
    try {
      alertas = await _apiService.obtenerAlertas(comercianteId);
    } catch (e) {
      debugPrint("Error al obtener alertas: $e");
      alertas = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refrescarDespuesAceptar() async {
    await obtenerAlertas();
  }
  Future<void> crearAlerta({required int comercianteId, required String mensaje}) async {
    await _apiService.crearAlerta(comercianteId: comercianteId, mensaje: mensaje);
  }
}

