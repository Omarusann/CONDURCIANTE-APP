// lib/modelos/viaje_model.dart

// Representa la estructura de un Viaje, tal como se define en el diagrama.
// Es la 'M' (Modelo) en MVVM.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../servicios/api_service.dart';

enum TipoVehiculo {carro,camioneta,camion }

class VehiculoModel {

  final ApiService _apiService = ApiService();
  final int? id_vehiculo;
  final String placas;
  TipoVehiculo tipoVehiculo;
  final String modelo;
  final String color;
  final int idConductor;

  VehiculoModel({
    this.id_vehiculo,
    required this.placas,
    required this.tipoVehiculo,
    required this.modelo,
    required this.color,
    required this.idConductor,
  });

  Map<String, dynamic> toJson() =>
      {
        "placas": placas,
        "tipoVehiculo": tipoVehiculo.name,
        "modelo": modelo,
        "color": color,
        "conductor_id": idConductor,
      };

  factory VehiculoModel.fromJson(Map<String, dynamic> json) {
    return VehiculoModel(
      id_vehiculo: json['id_vehiculo'],
      placas: json['placas'],
      tipoVehiculo: TipoVehiculo.values.firstWhere(
            (e) => e.name == json['tipoVehiculo'],
        orElse: () => TipoVehiculo.carro,
      ),
      modelo: json['modelo'],
      color: json['color'],
      idConductor: json['conductor_id'] ?? 0,
    );
  }
  // Iteracion 2
  void agregarTipoVehiculo(TipoVehiculo tipo) {
    tipoVehiculo = tipo;
    print("Tipo de transporte agregado: $tipoVehiculo");
  }
}