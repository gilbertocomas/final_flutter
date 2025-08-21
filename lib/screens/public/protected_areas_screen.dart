import 'package:flutter/material.dart';
import 'package:proyecto_final/models/area_protegida_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProtectedAreasScreen extends StatefulWidget {
  const ProtectedAreasScreen({super.key});

  @override
  _ProtectedAreasScreenState createState() => _ProtectedAreasScreenState();
}

class _ProtectedAreasScreenState extends State<ProtectedAreasScreen> {
  List<AreaProtegida> _areas = [];
  List<AreaProtegida> _filteredAreas = [];
  bool _isLoading = true;
  String _error = '';
  String _searchQuery = '';
  String? _selectedType;

  final List<String> _types = [
    'parque_nacional',
    'reserva_cientifica',
    'monumento_natural',
    'refugio_vida_silvestre'
  ];

  final Map<String, String> _typeLabels = {
    'parque_nacional': 'Parque Nacional',
    'reserva_cientifica': 'Reserva Científica',
    'monumento_natural': 'Monumento Natural',
    'refugio_vida_silvestre': 'Refugio de Vida Silvestre',
  };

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
          _filteredAreas = _areas;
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

  void _filterAreas() {
    setState(() {
      _filteredAreas = _areas.where((area) {
        final matchesSearch = area.nombre
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            area.descripcion.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesType = _selectedType == null || area.tipo == _selectedType;
        return matchesSearch && matchesType;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Áreas Protegidas')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando áreas protegidas...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Buscar área protegida',
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (value) {
                              _searchQuery = value;
                              _filterAreas();
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _selectedType,
                            decoration: const InputDecoration(
                              labelText: 'Filtrar por tipo',
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('Todos los tipos'),
                              ),
                              ..._types.map((type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(_typeLabels[type] ?? type),
                                  )),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value;
                              });
                              _filterAreas();
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _filteredAreas.isEmpty
                          ? const Center(child: Text('No se encontraron áreas'))
                          : ListView.builder(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: _filteredAreas.length,
                              itemBuilder: (context, index) {
                                final area = _filteredAreas[index];
                                return Card(
                                  elevation: 4,
                                  margin: const EdgeInsets.only(bottom: 16.0),
                                  child: InkWell(
                                    onTap: () {
                                      _showAreaDetails(area);
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        CachedNetworkImage(
                                          imageUrl:
                                              Helpers.getImageUrl(area.imagen),
                                          height: 200,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const CircularProgressIndicator(),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.forest),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                area.nombre,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                _typeLabels[area.tipo] ??
                                                    area.tipo,
                                                style: const TextStyle(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                area.ubicacion,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'Superficie: ${area.superficie}',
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
                    ),
                  ],
                ),
    );
  }

  void _showAreaDetails(AreaProtegida area) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(area.nombre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CachedNetworkImage(
                imageUrl: Helpers.getImageUrl(area.imagen),
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.forest),
              ),
              const SizedBox(height: 16),
              Text(
                'Tipo: ${_typeLabels[area.tipo] ?? area.tipo}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ubicación: ${area.ubicacion}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                'Superficie: ${area.superficie}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                area.descripcion,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 16),
              if (area.latitud != 0 && area.longitud != 0)
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/protected-areas-map',
                        arguments: area);
                  },
                  child: const Text('Ver en mapa'),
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
