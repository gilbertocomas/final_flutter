class Medida {
  final String id;
  final String titulo;
  final String descripcion;
  final String categoria;
  final String icono;

  Medida({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.icono,
  });

  factory Medida.fromJson(Map<String, dynamic> json) {
    return Medida(
      id: json['id'] ?? '',
      titulo: json['titulo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      categoria: json['categoria'] ?? '',
      icono: json['icono'] ?? '',
    );
  }
}
