class Usuario {
  final String id;
  final String cedula;
  final String nombre;
  final String apellido;
  final String correo;
  final String telefono;

  Usuario({
    required this.id,
    required this.cedula,
    required this.nombre,
    required this.apellido,
    required this.correo,
    required this.telefono,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] ?? '',
      cedula: json['cedula'] ?? '',
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      correo: json['correo'] ?? '',
      telefono: json['telefono'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cedula': cedula,
      'nombre': nombre,
      'apellido': apellido,
      'correo': correo,
      'telefono': telefono,
    };
  }
}
