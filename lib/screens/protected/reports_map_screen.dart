import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:proyecto_final/models/reporte_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';

class ReportsMapScreen extends StatefulWidget {
  const ReportsMapScreen({super.key});

  @override
  _ReportsMapScreenState createState() => _ReportsMapScreenState();
}

class _ReportsMapScreenState extends State<ReportsMapScreen> {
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
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de Reportes')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando mapa...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : FlutterMap(
                  options: MapOptions(
                    center:
                        const LatLng(18.7357, -70.1627), // República Dominicana
                    zoom: 8.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: _reportes
                          .where((reporte) =>
                              reporte.latitud != 0 && reporte.longitud != 0)
                          .map((reporte) => Marker(
                                point:
                                    LatLng(reporte.latitud, reporte.longitud),
                                width: 40,
                                height: 40,
                                builder: (context) => GestureDetector(
                                  onTap: () {
                                    _showReportPopup(reporte);
                                  },
                                  child: Icon(
                                    Icons.report,
                                    color: _getStatusColor(reporte.estado),
                                    size: 40,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
    );
  }

  void _showReportPopup(Reporte reporte) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reporte.titulo),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Estado: ${reporte.estado}'),
              Text('Código: ${reporte.codigo}'),
              Text('Fecha: ${Helpers.formatDateTime(reporte.fecha)}'),
              const SizedBox(height: 8),
              Text(
                reporte.descripcion.length > 100
                    ? '${reporte.descripcion.substring(0, 100)}...'
                    : reporte.descripcion,
              ),
              if (reporte.comentarioMinisterio != null)
                Text(
                  'Comentario: ${reporte.comentarioMinisterio!.length > 50 ? '${reporte.comentarioMinisterio!.substring(0, 50)}...' : reporte.comentarioMinisterio!}',
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(
                context,
                '/report-detail',
                arguments: reporte,
              );
            },
            child: const Text('Ver Detalles'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
