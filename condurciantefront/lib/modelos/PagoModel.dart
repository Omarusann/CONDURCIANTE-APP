
class PagoModel {
  final int idPago;
  double total; // viene de la oferta
  String estadoPago; // Pendiente / Pagado

  PagoModel({
    required this.idPago,
    required this.total,
    required this.estadoPago,
  });

  factory PagoModel.fromJson(Map<String, dynamic> json, double totalOferta) {
    return PagoModel(
      idPago: json['id_pago'],
      total: totalOferta,
      estadoPago: json['estadoPago'] ?? 'Pendiente',
    );
  }

  Map<String, dynamic> toJson() => {
    'id_pago': idPago,
    'total': total,
    'estadoPago': estadoPago,
  };
}
