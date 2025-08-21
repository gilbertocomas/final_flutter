import 'package:flutter/material.dart';
import 'package:proyecto_final/models/medida_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';

class MeasuresScreen extends StatefulWidget {
  const MeasuresScreen({super.key});

  @override
  _MeasuresScreenState createState() => _MeasuresScreenState();
}

class _MeasuresScreenState extends State<MeasuresScreen> {
  List<Medida> _medidas = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadMedidas();
  }

  Future<void> _loadMedidas() async {
    try {
      final response = await ApiService.get('/medidas');
      if (response is List) {
        setState(() {
          _medidas = response.map((item) => Medida.fromJson(item)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar las medidas: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Medidas Ambientales')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando medidas...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _medidas.isEmpty
                  ? const Center(child: Text('No hay medidas disponibles'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _medidas.length,
                      itemBuilder: (context, index) {
                        final medida = _medidas[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.only(bottom: 16.0),
                          child: ListTile(
                            leading: Image.network(
                              Helpers.getImageUrl(medida.icono),
                              width: 40,
                              height: 40,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.eco, size: 40),
                            ),
                            title: Text(
                              medida.titulo,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              medida.descripcion.length > 100
                                  ? '${medida.descripcion.substring(0, 100)}...'
                                  : medida.descripcion,
                            ),
                            onTap: () {
                              _showMeasureDetails(medida);
                            },
                          ),
                        );
                      },
                    ),
    );
  }

  void _showMeasureDetails(Medida medida) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(medida.titulo),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (medida.icono.isNotEmpty)
                Center(
                  child: Image.network(
                    Helpers.getImageUrl(medida.icono),
                    width: 80,
                    height: 80,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.eco, size: 80),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                medida.descripcion,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 8),
              if (medida.categoria.isNotEmpty)
                Text(
                  'Categoría: ${medida.categoria}',
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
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
