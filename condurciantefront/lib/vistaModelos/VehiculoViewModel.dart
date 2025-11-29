// lib/vistaModelos/viaje_viewmodel.dart

import 'package:condurciante/modelos/VehiculoModel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../modelos/VehiculoModel.dart';
import '../servicios/api_service.dart';
import 'UsuarioViewModel.dart';

class VehiculoViewModel extends ChangeNotifier {
  UsuarioViewModel? usuarioVM;

  VehiculoViewModel(this.usuarioVM);

  final ApiService _apiService = ApiService();

  // --- ESTADO GENERAL ---
  bool _isLoading = false;
  String _errorMessage = "";
  VehiculoModel? vehiculo;
  List<VehiculoModel> _vehiculosDisponibles = [];
  TipoVehiculo _tipoVehiculo = TipoVehiculo.carro;
  bool _vehiculoRegistrado = false;


  bool get vehiculoRegistrado => _vehiculoRegistrado;

  // --- GETTERS ---
  bool get isLoading => _isLoading;

  String get errorMessage => _errorMessage;

  List<VehiculoModel> get vehiculosDisponibles => _vehiculosDisponibles;

  TipoVehiculo get tipoDeVehiculo => _tipoVehiculo;

  // --- MÉTODOS PRINCIPALES ---
  Future<void> obtenerVehiculo() async {
    _isLoading = true;
    _errorMessage = "";
    notifyListeners();
    try {
      final data = await _apiService.obtenerVehiculos();
      _vehiculosDisponibles = data
          .map((v) => VehiculoModel.fromJson(v as Map<String, dynamic>))
          .toList();
      _vehiculoRegistrado = _vehiculosDisponibles.isNotEmpty;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint("Error al obtener vehiculos: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  void setTipoVehiculo(TipoVehiculo tipo) {
    _tipoVehiculo = tipo;
    notifyListeners();
  }

  void marcarVehiculoRegistrado() {
    _vehiculoRegistrado = true;
    notifyListeners();
  }


  // --- AGREGAR VEHÍCULO ---
  Future<void> agregarVehiculo({
    required String placas,
    required TipoVehiculo tipoVehiculo,
    required String modelo,
    required String color,
    required BuildContext context,
  }) async {
    try {
      // VALIDAR usuarioVM
      if (usuarioVM == null) {
        throw Exception("usuarioVM es null en VehiculoViewModel.");
      }

      // VALIDAR ID DEL CONDUCTOR
      final int? idConductorNullable = usuarioVM!.idConductor;

      if (idConductorNullable == null || idConductorNullable == 0) {
        throw Exception("No se pudo obtener el ID del conductor.");
      }

      final nuevoVehiculo = VehiculoModel(
        placas: placas,
        tipoVehiculo: tipoVehiculo,
        modelo: modelo,
        color: color,
        idConductor: idConductorNullable,
      );

      nuevoVehiculo.agregarTipoVehiculo(_tipoVehiculo);

      debugPrint("📤 Enviando vehículo al backend: ${nuevoVehiculo.toJson()}");

      // 🚀 1. Crear el vehículo
      final vehiculoCreadoJson = await _apiService.agregarVehiculo(
        nuevoVehiculo,
        idConductorNullable,
      );
      final vehiculoCreado = VehiculoModel.fromJson(vehiculoCreadoJson);

      // 🚀 2. **GUARDAR EL ID DEL VEHÍCULO EN UsuarioViewModel**
      if (vehiculoCreado.id_vehiculo != null) {
        usuarioVM!.idVehiculo = vehiculoCreado.id_vehiculo;
        usuarioVM!.notifyListeners();
        debugPrint(
            "✔ ID de vehículo guardado en UsuarioViewModel: ${vehiculoCreado
                .id_vehiculo}");
      }

      // 🚀 3. Agregar a la lista local
      _vehiculosDisponibles.add(vehiculoCreado);
      _vehiculoRegistrado = true;
      notifyListeners();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Vehículo creado correctamente"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Error al crear vehículo: $e");

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error al crear vehículo: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // --- MODIFICAR VEHÍCULO ---
  Future<void> modificarVehiculo({
    required String placas,
    required TipoVehiculo tipoVehiculo,
    required BuildContext context,
    required String modelo,
    required String color,
  }) async {
    try {
      final int? idVehiculoActual = usuarioVM
          ?.idVehiculo; // 👈 Obtenemos el ID del vehículo
      if (idVehiculoActual == null) {
        throw Exception("No se encontró el ID del vehículo para modificar");
      }

      final vehiculoActualizado = VehiculoModel(
        id_vehiculo: idVehiculoActual,
        // 👈 Lo usamos aquí
        placas: placas,
        tipoVehiculo: tipoVehiculo,
        modelo: modelo,
        color: color,
        idConductor: usuarioVM!.idConductor!, // ID del conductor
      );

      final json = await _apiService.modificarVehiculo(vehiculoActualizado);
      final vehiculoFinal = VehiculoModel.fromJson(json);

      // actualizar lista local
      final index = _vehiculosDisponibles.indexWhere((v) =>
      v.id_vehiculo == idVehiculoActual);
      if (index != -1) {
        _vehiculosDisponibles[index] = vehiculoFinal;
      }

      _vehiculoRegistrado = true;
      notifyListeners();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Vehículo modificado correctamente"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Error al modificar vehículo: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error al modificar vehículo: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<bool> eliminarVehiculo(int? idVehiculo, int? idConductor) async {
    if (idVehiculo == null) {
      return false;
    }

    try {
      await _apiService.eliminarVehiculo(idVehiculo);

      usuarioVM?.idVehiculo = null;

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}

