// lib/modelos/oferta_model.dart

import 'ViajeModel.dart';

class OfertaModel {
  final int? id_oferta;
  final List<DateTime> dias; // Lista de días
  final int cantidadViajes;
  final TipoDeViaje tipoViaje;
  final List<String> diasPredeterminados; // Ej: ["lunes-miercoles","martes-jueves"]
  final ViajeModel viaje; // Relación con el viaje
  final List<String> tiposTransporte; // Opcional, similar a tu agregarTipoTransporte
  final DateTime horaInicio;
  final DateTime horaFin;
  double precio;
  final String disponibles;
  final int idComerciante;
  final int idViaje;
  OfertaModel({
    this.id_oferta,
    required this.dias,
    required this.cantidadViajes,
    required this.tipoViaje,
    required this.diasPredeterminados,
    required this.viaje,
    this.tiposTransporte = const [],
    required this.precio,
    required this.horaInicio,
    required this.horaFin,
    required this.disponibles,
    required this.idComerciante,
    required this.idViaje,
  });

  // --- Métodos del Modelo ---
  void agregarTipoTransporte(String tipo) {
    if (!tiposTransporte.contains(tipo)) {
      tiposTransporte.add(tipo);
      print("Tipo de transporte agregado: $tipo");
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id_oferta': id_oferta,
      'dias': dias.map((d) => d.toIso8601String()).toList(),
      'cantidadViajes': cantidadViajes,
      'tipoViaje': tipoViaje.toString().split('.').last,
      'diasPredeterminados': diasPredeterminados.join(','),
      'id_viaje': viaje.idViaje,
      'tiposTransporte': tiposTransporte.join(','),
      "horaInicio": "${horaInicio.hour.toString().padLeft(2, '0')}:"
          "${horaInicio.minute.toString().padLeft(2, '0')}:"
          "${horaInicio.second.toString().padLeft(2, '0')}",
      "horaFin": "${horaFin.hour.toString().padLeft(2, '0')}:"
          "${horaFin.minute.toString().padLeft(2, '0')}:"
          "${horaFin.second.toString().padLeft(2, '0')}",
      'precio': precio,
      'disponibles': disponibles,
      'id_comerciante': idComerciante,
      'id_viaje': idViaje,
    };
  }
  Map<String, dynamic> toJsonUpdateWithViajeFull() {
    return {
      'dias': dias.map((d) => d.toIso8601String()).toList(),
      'cantidadViajes': cantidadViajes,
      'tipoViaje': tipoViaje.toString().split('.').last,
      'diasPredeterminados': diasPredeterminados.join(','),
      'id_viaje': viaje.idViaje,
      "horaInicio": "${horaInicio.hour.toString().padLeft(2, '0')}:"
          "${horaInicio.minute.toString().padLeft(2, '0')}:"
          "${horaInicio.second.toString().padLeft(2, '0')}",
      "horaFin": "${horaFin.hour.toString().padLeft(2, '0')}:"
          "${horaFin.minute.toString().padLeft(2, '0')}:"
          "${horaFin.second.toString().padLeft(2, '0')}",
      'precio': precio,
      'disponibles': disponibles,
      'id_comerciante': idComerciante,
      'id_viaje': idViaje,
    };
  }

  factory OfertaModel.fromJson(Map<String, dynamic> json) {
    print("Oferta raw JSON: $json");
    // Convertir tipoViaje de string a enum
    TipoDeViaje tipo = TipoDeViaje.values.firstWhere(
          (e) => e.toString().split('.').last == json['tipoViaje'],
      orElse: () => TipoDeViaje.ida,
    );

    // Convertir diasPredeterminados de string a lista
    List<String> diasPred = [];
    if (json['diasPredeterminados'] != null &&
        json['diasPredeterminados'].toString().isNotEmpty) {
      diasPred = json['diasPredeterminados']
          .toString()
          .split(RegExp(r'[-,]'))
          .map((e) => e.trim())
          .toList();
    }
    List<DateTime> dias = [];
    final rawDias = json['dias'];
    if (rawDias is List) {
      dias = rawDias
          .map((d) => DateTime.tryParse(d.toString()) ?? DateTime.now())
          .toList();
    } else if (rawDias is int) {
      dias = [DateTime.now().add(Duration(days: rawDias))];
    } else if (rawDias is String && rawDias.isNotEmpty) {
      dias = [DateTime.tryParse(rawDias) ?? DateTime.now()];
    } else {
      dias = [DateTime.now()];
    }

    // Crear un viaje placeholder si no viene completo
    ViajeModel viaje;

    if (json['id_viaje'] is Map) {
      // Caso 1: el backend manda el viaje completo
      viaje = ViajeModel.fromJson(json['id_viaje']);
    } else if (json['viaje'] is Map) {
      // Caso 2: algunos endpoints mandan "viaje" en vez de "id_viaje"
      viaje = ViajeModel.fromJson(json['viaje']);
    } else {
      // Caso 3: solo viene el id_viaje
      viaje = ViajeModel(
        idViaje: json['id_viaje'] ?? 0,
        tipoTransporte: TipoTransporte.moderado,
        puntoInicio: '',
        puntoDestino: '',
        tipoMercancia: TipoMercancia.moderada,
        nota: '',
      );
    }
    return OfertaModel(
      id_oferta: json['id_oferta'] is int
          ? json['id_oferta']
          : int.tryParse(json['id_oferta']?.toString() ?? '0') ?? 0,
      dias: dias,
      cantidadViajes: json['cantidadViajes'] ?? 1,
      tipoViaje: tipo,
      diasPredeterminados: diasPred,
      viaje: viaje,
      tiposTransporte: json['tiposTransporte'] != null
          ? json['tiposTransporte']
          .toString()
          .split(',')
          .map((e) => e.trim())
          .toList()
          : [],
      horaInicio: json['horaInicio'] != null
          ? DateTime.tryParse("2025-01-01 ${json['horaInicio']}") ??
          DateTime.now()
          : DateTime.now(),
      horaFin: json['horaFin'] != null
          ? DateTime.tryParse("2025-01-01 ${json['horaFin']}") ?? DateTime.now()
          : DateTime.now(),
      precio: json['precio'] != null
          ? double.tryParse(json['precio'].toString()) ?? 0.0
          : 0.0,
      disponibles: json['disponibles']?.toString() ?? '0',
      idComerciante: json['id_comerciante'] ??
          (json['comerciante'] is int
              ? json['comerciante']
              : (json['comerciante']?['id_comerciante'] ?? 0)),
      idViaje:viaje.idViaje,
    );
  }
}