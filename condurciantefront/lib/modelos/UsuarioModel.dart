
class UsuarioModel {
  final int id;
  final String username;
  final String nombre;
  final String apPaterno;
  final String apMaterno;

  UsuarioModel({
    required this.id,
    required this.username,
    required this.nombre,
    required this.apPaterno,
    required this.apMaterno,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      id: json['id'],
      username: json['username'],
      nombre: json['nombre'],
      apPaterno: json['ap_paterno'],
      apMaterno: json['ap_materno'],
    );
  }
}