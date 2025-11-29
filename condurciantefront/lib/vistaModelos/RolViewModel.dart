import 'package:flutter/material.dart';
import '../modelos/RolModel.dart';
import '../servicios/api_service.dart';
import 'UsuarioViewModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RolViewModel extends ChangeNotifier {
  // =============== ESTADO LOCAL ===============
  RolUsuario _rolActual = RolUsuario.indefinido;
  String _errorMessage = '';

  RolUsuario get rolActual => _rolActual;
  String get errorMessage => _errorMessage;

  // =============== ACTIVAR ROL EN BACKEND ===============
  Future<bool> activarRolEnBackend(
      RolUsuario rol,
      UsuarioViewModel usuarioVM,
      ) async {
    final rolString = rolToString(rol);
    final token = await ApiService.obtenerToken();
    debugPrint("TOKEN antes de activar rol: $token");

    try {
      final data = await ApiService.post(
        "usuario/activar-rol",
        {"rol": rolString},
      );

      debugPrint("RESPUESTA ACTIVAR ROL: $data");

      if (data["status"] == "ok") {
        // ------------------- COMERCIANTE -------------------
        if (rol == RolUsuario.comerciante) {
          final int idComerciante = data["id_comerciante"];
          usuarioVM.setIdComerciante(idComerciante);
          // Opcional: podrías guardar en SharedPreferences si quieres persistencia
          // final prefs = await SharedPreferences.getInstance();
          // await prefs.setInt("id_comerciante", idComerciante);
        }

        // ------------------- CONDUCTOR -------------------
        if (rol == RolUsuario.conductor) {
          final int idConductor = data["id_conductor"];
          usuarioVM.setIdConductor(idConductor);

          // Guardar el id_conductor en SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt("id_conductor", idConductor);
          debugPrint("ID Conductor guardado en SharedPreferences: $idConductor");
        }

        return true;
      }

      _errorMessage = data["error"] ?? "No se pudo activar el rol.";
      return false;

    } catch (e) {
      debugPrint("ERROR activando rol: $e");
      _errorMessage = "Error de comunicación con el servidor.";
      return false;
    }
  }

  // =============== MÉTODO PRINCIPAL LLAMADO POR LA VISTA ===============
  Future<bool> seleccionarRol(
      RolUsuario nuevoRol,
      UsuarioViewModel usuarioVM,
      ) async {

    bool backendOK = await activarRolEnBackend(nuevoRol, usuarioVM);

    if (!backendOK) return false;

    _rolActual = nuevoRol;
    _errorMessage = '';
    notifyListeners();

    return true;
  }
}
