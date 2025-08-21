class Servicio {
  final String id;
  final String nombre;
  final String descripcion;
  final String icono;

  Servicio({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.icono,
  });

  factory Servicio.fromJson(Map<String, dynamic> json) {
    return Servicio(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      icono: json['icono'] ?? '',
    );
  }
}
