import 'OfertaModel.dart';
import 'PagoModel.dart';
import 'ViajeModel.dart';

class AcuerdoModel {
  final int idAcuerdo;
  final String estadoAcuerdo;
  final int viajesRealizados;
  final OfertaModel oferta;
  final PagoModel pago;
  final int conductorId;
  final int comercianteId;

  AcuerdoModel({
    required this.idAcuerdo,
    required this.estadoAcuerdo,
    required this.viajesRealizados,
    required this.oferta,
    required this.pago,
    required this.conductorId,
    required this.comercianteId,
  });

  factory AcuerdoModel.fromJson(Map<String, dynamic> json) {
    // Construir la oferta
    OfertaModel oferta;
    if (json['oferta'] is Map<String, dynamic>) {
      oferta = OfertaModel.fromJson(json['oferta']);
    } else {
      // Solo id_oferta o campos sueltos
      oferta = OfertaModel(
        id_oferta: json['id_oferta'] ?? 0,
        dias: [DateTime.now()],
        cantidadViajes: json['cantidadViajes'] ?? 0,
        tipoViaje: json['tipoViaje'] != null
            ? TipoDeViaje.values[json['tipoViaje']]
            : TipoDeViaje.ida,
        diasPredeterminados: [],
        viaje: json['viaje'] is Map<String, dynamic>
            ? ViajeModel.fromJson(json['viaje'])
            : ViajeModel(
          idViaje: json['id_viaje'] ?? 0,
          tipoTransporte: json['tipoTransporte'] != null
              ? TipoTransporte.values[json['tipoTransporte']]
              : TipoTransporte.moderado,
          puntoInicio: json['puntoInicio'] ?? '',
          puntoDestino: json['puntoDestino'] ?? '',
          tipoMercancia: json['tipoMercancia'] != null
              ? TipoMercancia.values[json['tipoMercancia']]
              : TipoMercancia.moderada,
          nota: json['nota'] ?? '',
        ),
        tiposTransporte: [],
        precio: json['precio']?.toDouble() ?? 0.0,
        horaInicio: json['horaInicio'] != null
            ? DateTime.parse(json['horaInicio'])
            : DateTime.now(),
        horaFin: json['horaFin'] != null
            ? DateTime.parse(json['horaFin'])
            : DateTime.now(),
        disponibles: json['disponibles'] ?? '0',
        idComerciante: json['id_comerciante'] ?? 0,
        idViaje: json['id_viaje'] ?? 0,
      );
    }

    // Construir el pago
    PagoModel pago;
    if (json['pago'] is Map<String, dynamic>) {
      pago = PagoModel.fromJson(json['pago'], oferta.precio);
    } else {
      pago = PagoModel(
        idPago: json['id_pago'] ?? 0,
        total: oferta.precio,
        estadoPago: 'Pendiente',
      );
    }

    // Construir el acuerdo
    return AcuerdoModel(
      idAcuerdo: json['id_acuerdo'] ?? 0,
      estadoAcuerdo: json['estadoAcuerdo'] ?? 'Activo',
      viajesRealizados: json['viajesRealizados'] ?? 0,
      oferta: oferta,
      pago: pago,
      conductorId: json['id_conductor'] ?? 0,
      comercianteId: oferta.idComerciante,
    );
  }

}
