import 'package:flutter/material.dart';
import 'package:proyecto_final/models/reporte_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  _MyReportsScreenState createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  List<Reporte> _reportes = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final response = await ApiService.get('/reportes');
      if (response is List) {
        setState(() {
          _reportes = response.map((item) => Reporte.fromJson(item)).toList();
          _reportes.sort((a, b) => b.fecha.compareTo(a.fecha));
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar los reportes: $e';
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pendiente':
        return Colors.orange;
      case 'en_revision':
        return Colors.blue;
      case 'atendido':
        return Colors.green;
      case 'cerrado':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pendiente':
        return 'Pendiente';
      case 'en_revision':
        return 'En Revisión';
      case 'atendido':
        return 'Atendido';
      case 'cerrado':
        return 'Cerrado';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Reportes')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando reportes...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _reportes.isEmpty
                  ? const Center(child: Text('No tienes reportes enviados'))
                  : RefreshIndicator(
                      onRefresh: _loadReports,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _reportes.length,
                        itemBuilder: (context, index) {
                          final reporte = _reportes[index];
                          return Card(
                            elevation: 4,
                            margin: const EdgeInsets.only(bottom: 16.0),
                            child: InkWell(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/report-detail',
                                  arguments: reporte,
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          reporte.titulo,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Chip(
                                          label: Text(
                                            _getStatusText(reporte.estado),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                          backgroundColor:
                                              _getStatusColor(reporte.estado),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      reporte.descripcion.length > 100
                                          ? '${reporte.descripcion.substring(0, 100)}...'
                                          : reporte.descripcion,
                                    ),
                                    const SizedBox(height: 8),
                                    if (reporte.foto.isNotEmpty)
                                      CachedNetworkImage(
                                        imageUrl:
                                            Helpers.getImageUrl(reporte.foto),
                                        height: 150,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            const CircularProgressIndicator(),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.photo),
                                      ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Código: ${reporte.codigo}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      'Fecha: ${Helpers.formatDateTime(reporte.fecha)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
