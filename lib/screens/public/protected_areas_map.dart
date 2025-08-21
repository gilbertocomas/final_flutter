import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:proyecto_final/models/area_protegida_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';

class ProtectedAreasMap extends StatefulWidget {
  final AreaProtegida? selectedArea;

  const ProtectedAreasMap({super.key, this.selectedArea});

  @override
  _ProtectedAreasMapState createState() => _ProtectedAreasMapState();
}

class _ProtectedAreasMapState extends State<ProtectedAreasMap> {
  List<AreaProtegida> _areas = [];
  bool _isLoading = true;
  String _error = '';
  LatLng? _center;
  double _zoom = 10.0;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    try {
      final response = await ApiService.get('/areas_protegidas');
      if (response is List) {
        setState(() {
          _areas =
              response.map((item) => AreaProtegida.fromJson(item)).toList();

          // Si hay un área seleccionada, centrar el mapa en ella
          if (widget.selectedArea != null) {
            _center = LatLng(
              widget.selectedArea!.latitud,
              widget.selectedArea!.longitud,
            );
            _zoom = 13.0;
          } else if (_areas.isNotEmpty) {
            // Centrar en República Dominicana por defecto
            _center = const LatLng(18.7357, -70.1627);
            _zoom = 8.0;
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar las áreas protegidas: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de Áreas Protegidas')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando mapa...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _center == null
                  ? const Center(child: Text('No hay datos de ubicación'))
                  : FlutterMap(
                      options: MapOptions(
                        center: _center!,
                        zoom: _zoom,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                          subdomains: const ['a', 'b', 'c'],
                        ),
                        MarkerLayer(
                          markers: _areas
                              .where((area) =>
                                  area.latitud != 0 && area.longitud != 0)
                              .map((area) => Marker(
                                    point: LatLng(area.latitud, area.longitud),
                                    width: 40,
                                    height: 40,
                                    builder: (context) => GestureDetector(
                                      onTap: () {
                                        _showAreaPopup(area);
                                      },
                                      child: const Icon(
                                        Icons.forest,
                                        color: Colors.green,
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

  void _showAreaPopup(AreaProtegida area) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(area.nombre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (area.imagen.isNotEmpty)
                Image.network(
                  Helpers.getImageUrl(area.imagen),
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.forest, size: 60),
                ),
              const SizedBox(height: 16),
              Text(
                area.descripcion.length > 200
                    ? '${area.descripcion.substring(0, 200)}...'
                    : area.descripcion,
              ),
              const SizedBox(height: 8),
              Text('Ubicación: ${area.ubicacion}'),
              Text('Superficie: ${area.superficie}'),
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
