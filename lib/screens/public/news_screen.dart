import 'package:flutter/material.dart';
import 'package:proyecto_final/models/noticia_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  _NewsScreenState createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<Noticia> _noticias = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadNoticias();
  }

  Future<void> _loadNoticias() async {
    try {
      final response = await ApiService.get('/noticias');
      if (response is List) {
        setState(() {
          _noticias = response.map((item) => Noticia.fromJson(item)).toList();
          _noticias.sort((a, b) => b.fecha.compareTo(a.fecha));
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar las noticias: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Noticias Ambientales')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando noticias...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _noticias.isEmpty
                  ? const Center(child: Text('No hay noticias disponibles'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _noticias.length,
                      itemBuilder: (context, index) {
                        final noticia = _noticias[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.only(bottom: 16.0),
                          child: InkWell(
                            onTap: () {
                              _showNewsDetails(noticia);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                CachedNetworkImage(
                                  imageUrl: Helpers.getImageUrl(noticia.imagen),
                                  height: 200,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        noticia.titulo,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        noticia.resumen,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        Helpers.formatDate(noticia.fecha),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }

  void _showNewsDetails(Noticia noticia) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(noticia.titulo),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CachedNetworkImage(
                imageUrl: Helpers.getImageUrl(noticia.imagen),
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
              const SizedBox(height: 16),
              Text(
                noticia.contenido,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 8),
              Text(
                'Publicado: ${Helpers.formatDateTime(noticia.fecha)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
