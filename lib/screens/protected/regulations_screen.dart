import 'package:flutter/material.dart';
import 'package:proyecto_final/models/normativa_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

class RegulationsScreen extends StatefulWidget {
  const RegulationsScreen({super.key});

  @override
  _RegulationsScreenState createState() => _RegulationsScreenState();
}

class _RegulationsScreenState extends State<RegulationsScreen> {
  List<Normativa> _normativas = [];
  List<Normativa> _filteredNormativas = [];
  bool _isLoading = true;
  bool _isCheckingAuth = true;
  String _error = '';
  String _searchQuery = '';
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    if (!isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    setState(() {
      _isCheckingAuth = false;
    });
    _loadNormativas();
  }

  Future<void> _loadNormativas() async {
    try {
      final response = await ApiService.get('/normativas');
      if (response is List) {
        setState(() {
          _normativas =
              response.map((item) => Normativa.fromJson(item)).toList();
          _filteredNormativas = _normativas;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar las normativas: $e';
        _isLoading = false;
      });
    }
  }

  void _filterNormativas() {
    setState(() {
      _filteredNormativas = _normativas.where((normativa) {
        final matchesSearch = normativa.titulo
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            normativa.descripcion
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            normativa.numero.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesType =
            _selectedType == null || normativa.tipo == _selectedType;
        return matchesSearch && matchesType;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth) {
      return const Scaffold(
        body: LoadingIndicator(message: 'Verificando autenticación...'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Normativas Ambientales')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando normativas...')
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
                              labelText: 'Buscar normativa',
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (value) {
                              _searchQuery = value;
                              _filterNormativas();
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
                              ..._normativas
                                  .map((n) => n.tipo)
                                  .toSet()
                                  .map((type) => DropdownMenuItem(
                                        value: type,
                                        child: Text(type),
                                      )),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value;
                              });
                              _filterNormativas();
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _filteredNormativas.isEmpty
                          ? const Center(
                              child: Text('No se encontraron normativas'))
                          : ListView.builder(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: _filteredNormativas.length,
                              itemBuilder: (context, index) {
                                final normativa = _filteredNormativas[index];
                                return Card(
                                  elevation: 4,
                                  margin: const EdgeInsets.only(bottom: 16.0),
                                  child: ListTile(
                                    title: Text(
                                      normativa.titulo,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tipo: ${normativa.tipo}',
                                          style: const TextStyle(
                                            color: Colors.green,
                                          ),
                                        ),
                                        Text(
                                          'Número: ${normativa.numero}',
                                        ),
                                        Text(
                                          'Fecha: ${Helpers.formatDate(normativa.fechaPublicacion)}',
                                        ),
                                        if (normativa.descripcion.isNotEmpty)
                                          Text(
                                            normativa.descripcion.length > 100
                                                ? '${normativa.descripcion.substring(0, 100)}...'
                                                : normativa.descripcion,
                                          ),
                                      ],
                                    ),
                                    trailing: normativa.urlDocumento.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.download),
                                            onPressed: () => _openDocument(
                                                normativa.urlDocumento),
                                          )
                                        : null,
                                    onTap: () {
                                      _showRegulationDetails(normativa);
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }

  void _showRegulationDetails(Normativa normativa) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(normativa.titulo),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tipo: ${normativa.tipo}'),
              Text('Número: ${normativa.numero}'),
              Text('Fecha: ${Helpers.formatDate(normativa.fechaPublicacion)}'),
              const SizedBox(height: 16),
              Text(
                normativa.descripcion,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.justify,
              ),
            ],
          ),
        ),
        actions: [
          if (normativa.urlDocumento.isNotEmpty)
            TextButton(
              onPressed: () => _openDocument(normativa.urlDocumento),
              child: const Text('Ver Documento'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _openDocument(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se puede abrir el documento')),
      );
    }
  }
}
