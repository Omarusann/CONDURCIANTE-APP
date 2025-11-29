class AlertaModel {
  final int id;
  final int comercianteId;
  final String mensaje;
  final DateTime creadoEn;
  final bool leido;

  AlertaModel({
    required this.id,
    required this.comercianteId,
    required this.mensaje,
    required this.creadoEn,
    required this.leido,
  });
  factory AlertaModel.fromJson(Map<String, dynamic> json) {
    return AlertaModel(
      id: json['id'],
      comercianteId: json['comerciante'] ?? 0,
      mensaje: json['mensaje'] ?? '',
      creadoEn: DateTime.parse(json['creado_en']),
      leido: json['leido'] ?? false,
    );
  }
  // Para convertir objeto a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'comerciante': comercianteId,
      'mensaje': mensaje,
      'creado_en': creadoEn.toIso8601String(),
      'leido': leido,
    };
  }
}
