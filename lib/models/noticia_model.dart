class Noticia {
  final String id;
  final String titulo;
  final String resumen;
  final String contenido;
  final String imagen;
  final DateTime fecha;

  Noticia({
    required this.id,
    required this.titulo,
    required this.resumen,
    required this.contenido,
    required this.imagen,
    required this.fecha,
  });

  factory Noticia.fromJson(Map<String, dynamic> json) {
    return Noticia(
      id: json['id'] ?? '',
      titulo: json['titulo'] ?? '',
      resumen: json['resumen'] ?? '',
      contenido: json['contenido'] ?? '',
      imagen: json['imagen'] ?? '',
      fecha: DateTime.parse(json['fecha'] ?? DateTime.now().toString()),
    );
  }
}
