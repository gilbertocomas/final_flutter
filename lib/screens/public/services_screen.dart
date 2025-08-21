import 'package:flutter/material.dart';
import 'package:proyecto_final/models/servicio_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  _ServicesScreenState createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  List<Servicio> _servicios = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadServicios();
  }

  Future<void> _loadServicios() async {
    try {
      final response = await ApiService.get('/servicios');
      if (response is List) {
        setState(() {
          _servicios = response.map((item) => Servicio.fromJson(item)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar los servicios: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servicios')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando servicios...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _servicios.isEmpty
                  ? const Center(child: Text('No hay servicios disponibles'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _servicios.length,
                      itemBuilder: (context, index) {
                        final servicio = _servicios[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.only(bottom: 16.0),
                          child: ListTile(
                            leading: Image.network(
                              Helpers.getImageUrl(servicio.icono),
                              width: 40,
                              height: 40,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.construction, size: 40),
                            ),
                            title: Text(
                              servicio.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(servicio.descripcion),
                            onTap: () {
                              // Mostrar detalles del servicio
                              _showServiceDetails(servicio);
                            },
                          ),
                        );
                      },
                    ),
    );
  }

  void _showServiceDetails(Servicio servicio) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(servicio.nombre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Image.network(
                  Helpers.getImageUrl(servicio.icono),
                  width: 80,
                  height: 80,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.construction, size: 80),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                servicio.descripcion,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.justify,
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
