import 'dart:convert';
import 'package:flutter/material.dart';
import '../modelos/UsuarioModel.dart';
import '../modelos/VehiculoModel.dart';
import '../servicios/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UsuarioViewModel extends ChangeNotifier {
  UsuarioModel? usuario;
  String errorMessage = "";

  int? idComerciante;   // ← ya existía
  int? idConductor;     // ← agregado (NO afecta al comerciante)

  int? _idVehiculo;
  int? get idVehiculo => _idVehiculo;

  void setIdComerciante(int id) {
    idComerciante = id;
    notifyListeners();
  }

  void setIdConductor(int id) {
    idConductor = id;
    notifyListeners();
  }

  set idVehiculo(int? id) {
    _idVehiculo = id;
    notifyListeners();
  }

  Future<bool> registrarUsuario(
      String username,
      String password,
      String nombre,
      String apPaterno,
      String apMaterno, {
        bool esComerciante = false,
      }) async {
    try {
      final data = await ApiService.registrarUsuario({
        "username": username,
        "password": password,
        "nombre": nombre,
        "ap_paterno": apPaterno,
        "ap_materno": apMaterno,
      });

      if (data["status"] == "ok") {

        // Guardamos token
        ApiService.token = data["token"];
        await ApiService.guardarToken(data["token"]);

        usuario = UsuarioModel.fromJson(data["usuario"]);

        // Los IDs de roles SIEMPRE serán null aquí.
        idComerciante = null;
        idConductor = null;

        errorMessage = "";
        notifyListeners();
        return true;

      } else {
        errorMessage = data["message"] ?? "Error al registrar usuario";
        notifyListeners();
        return false;
      }

    } catch (e) {
      errorMessage = "Error de conexión o del servidor";
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      debugPrint("Intentando login con: $username");

      final data = await ApiService.post("usuario/login", {
        "username": username,
        "password": password
      });

      debugPrint("Respuesta del servidor LOGIN: $data");
      debugPrint("LLAVES DEL USUARIO: ${data["usuario"].keys}");

      if (data["status"] == "ok") {
        ApiService.token = data["token"];
        await ApiService.guardarToken(data["token"]);

        usuario = UsuarioModel.fromJson(data["usuario"]);

        // ===========================
        //   COMERCIANTE (NO TOCAR)
        // ===========================
        if (data["usuario"].containsKey("comerciante_id")) {
          idComerciante = data["usuario"]["comerciante_id"];
          debugPrint("ID Comerciante detectado: $idComerciante");
        } else {
          idComerciante = null;
        }

        // ===========================
        //        CONDUCTOR
        // ===========================
        if (data["usuario"].containsKey("conductor_id")) {
          idConductor = data["usuario"]["conductor_id"] as int?;
          debugPrint("ID Conductor detectado: $idConductor");

          final prefs = await SharedPreferences.getInstance();

          if (idConductor != null) {
            await prefs.setInt("id_conductor", idConductor!);
            debugPrint("ID Conductor guardado en SharedPreferences");

            // Guardamos también el idVehiculo si existe
            if (data["usuario"].containsKey("vehiculo_id") &&
                data["usuario"]["vehiculo_id"] != null) {
              _idVehiculo = data["usuario"]["vehiculo_id"] as int;
              await prefs.setInt("id_vehiculo", _idVehiculo!);
              debugPrint("ID Vehículo detectado y guardado: $_idVehiculo");
            } else {
              _idVehiculo = null;
              debugPrint("El usuario no tiene vehículo asignado");
            }
          } else {
            debugPrint("Conductor_id es null, NO se guarda en SharedPreferences");
            _idVehiculo = null;
          }
        } else {
          idConductor = null;
          _idVehiculo = null;
          debugPrint("El usuario no tiene conductor_id");
        }

        errorMessage = "";
        notifyListeners();
        return true;

      } else {
        errorMessage = data["message"] ?? "Usuario o contraseña incorrectos";
        debugPrint("Error login: $errorMessage");
        notifyListeners();
        return false;
      }

    } catch (e) {
      errorMessage = "Error de conexión o del servidor";
      debugPrint("EXCEPCIÓN en login: $e");
      notifyListeners();
      return false;
    }
  }

  //Perfil
  Future<void> obtenerPerfil() async {
    try {
      final response = await ApiService.getConToken("perfil/");
      final data = jsonDecode(response.body);

      usuario = UsuarioModel.fromJson(data);

      // SI EL PERFIL TIENE CONDUCTOR Y VEHICULO
      if (data.containsKey("conductor") && data["conductor"] != null) {
        idConductor = data["conductor"]["id_conductor"];
        _idVehiculo = data["conductor"]["vehiculo_id"];

        // Guardamos idConductor en SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt("id_conductor", idConductor!);
      }

      errorMessage = "";
      notifyListeners();
    } catch (e) {
      errorMessage = "Error al cargar la información del perfil.\nIntenta nuevamente.";
      notifyListeners();
    }
  }

  Future<bool> eliminarCuenta() async {
    try {
      final response = await ApiService.delete("usuario/eliminar-cuenta");
      final data = jsonDecode(response.body);

      if (data["mensaje"] != null) {
        usuario = null;
        idConductor = null;
        idComerciante = null;

        await ApiService.borrarToken();
        notifyListeners();
        return true;
      }

      errorMessage = "Error al eliminar cuenta";
      return false;

    } catch (e) {
      errorMessage = "Error del servidor al eliminar la cuenta";
      return false;
    }
  }

  Future<bool> eliminarVehiculo(int idVehiculo, BuildContext context) async {
    try {
      // 1️⃣ Crear instancia de ApiService
      final apiService = ApiService();

      // 2️⃣ Llamar al método de instancia
      await apiService.eliminarVehiculo(idVehiculo);

      // 3️⃣ Actualizar estado local y notificar
      _idVehiculo = null;
      notifyListeners();

      // 4️⃣ Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vehículo eliminado correctamente")),
      );

      return true;
    } catch (e) {
      // 5️⃣ Manejo de error
      errorMessage = "Error del servidor al eliminar el vehículo";
      notifyListeners();
      debugPrint('❌ Error al eliminar vehículo: $e');
      return false;
    }
  }

  Future<bool> cambiarContrasena({required String actual, required String nueva}) async {
    try {
      errorMessage = "";

      final response = await ApiService.cambiarContrasena({
        "contrasena_actual": actual,
        "contrasena_nueva": nueva,
      });

      if (response.statusCode == 200) {
        return true;
      } else {
        errorMessage = "Contraseña incorrecta o no válida";
        notifyListeners();
        return false;
      }

    } catch (e) {
      errorMessage = "Error al cambiar contraseña";
      notifyListeners();
      return false;
    }
  }

}
