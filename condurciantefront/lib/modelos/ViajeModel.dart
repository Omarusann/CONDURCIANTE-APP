enum TipoDeViaje { ida, vuelta, idaYVuelta }
enum TipoTransporte { ligero, moderado, pesado }
enum TipoMercancia { ligera, moderada, pesada }

class ViajeModel {
  final int idViaje;
  TipoTransporte tipoTransporte;
  final String puntoInicio;
  final String puntoDestino;
  TipoMercancia tipoMercancia;
  String nota;

  ViajeModel({
    required this.idViaje,
    required this.tipoTransporte,
    required this.puntoInicio,
    required this.puntoDestino,
    required this.tipoMercancia,
    required this.nota,
  });

  Map<String, dynamic> toJson() => {
    "id_viaje": idViaje,
    "tipoTransporte": tipoTransporte.name,
    "puntoInicio": puntoInicio,
    "puntoDestino": puntoDestino,
    "tipoMercancia": tipoMercancia.name,
    "nota": nota,
  };

  factory ViajeModel.fromJson(Map<String, dynamic> json) {
    // Debug: ver qué llega
    print("Viaje raw JSON: $json");

    return ViajeModel(
      idViaje: json['id_viaje'] is int
          ? json['id_viaje']
          : int.tryParse(json['id_viaje']?.toString() ?? '0') ?? 0,
      tipoTransporte: TipoTransporte.values.firstWhere(
            (e) =>
        e.name.toLowerCase() ==
            (json['tipoTransporte']?.toString().trim().toLowerCase() ?? ''),
        orElse: () => TipoTransporte.moderado,
      ),
      puntoInicio: json['puntoInicio']?.toString() ?? '',
      puntoDestino: json['puntoDestino']?.toString() ?? '',
      tipoMercancia: TipoMercancia.values.firstWhere(
            (e) =>
        e.name.toLowerCase() ==
            (json['tipoMercancia']?.toString().trim().toLowerCase() ?? ''),
        orElse: () => TipoMercancia.moderada,
      ),
      nota: json['nota']?.toString() ?? '',
    );
  }
// --- Métodos del Modelo (según el diagrama) ---
  // Por ahora son solo esqueletos, la lógica se añadirá después.
  void agregarPuntoInicio(String punto) {
    // TODO: Implementar la lógica para agregar el punto de inicio.
    print("Punto de inicio agregado: $punto");
  }

  void agregarPuntoDestino(String punto) {
    // TODO: Implementar la lógica para agregar el punto de destino.
    print("Punto de destino agregado: $punto");
  }

  // Iteracion 2
  void agregarTipoMercancia(TipoMercancia tipo) {
    // TODO: Implementar la lógica para agregar el tipo de mercancía.
    tipoMercancia = tipo;
    print("Tipo de mercancía agregado: $tipoMercancia");
  }

  // Iteracion 2
  void agregarTipoTransporte(TipoTransporte tipo) {
    tipoTransporte = tipo;
    print("Tipo de transporte agregado: $tipoTransporte");
  }
  void agregarNota(String nuevaNota) {
    // Actualiza el atributo de la clase
    // (como la propiedad es final, necesitas quitar "final" en la declaración del atributo)
    nota = nuevaNota;
    print("Nota agregada: $nota");
  }
}
