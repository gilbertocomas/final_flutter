class Video {
  final String id;
  final String titulo;
  final String descripcion;
  final String url;
  final String thumbnail;
  final String categoria;
  final String duracion;

  Video({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.url,
    required this.thumbnail,
    required this.categoria,
    required this.duracion,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'] ?? '',
      titulo: json['titulo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      url: json['url'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      categoria: json['categoria'] ?? '',
      duracion: json['duracion'] ?? '',
    );
  }
}
