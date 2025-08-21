import 'package:flutter/material.dart';
import 'package:proyecto_final/models/miembro_model.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  _TeamScreenState createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  List<Miembro> _miembros = [];
  bool _isLoading = true;
  String _error = '';
  String? _selectedDepartment;

  @override
  void initState() {
    super.initState();
    _loadTeam();
  }

  Future<void> _loadTeam() async {
    try {
      final response = await ApiService.get('/equipo');
      if (response is List) {
        setState(() {
          _miembros = response.map((item) => Miembro.fromJson(item)).toList();
          _miembros.sort((a, b) => a.orden.compareTo(b.orden));
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al cargar el equipo: $e';
        _isLoading = false;
      });
    }
  }

  List<String> get _departments {
    final departments = _miembros.map((m) => m.departamento).toSet().toList();
    departments.sort();
    return departments;
  }

  List<Miembro> get _filteredMembers {
    if (_selectedDepartment == null) return _miembros;
    return _miembros
        .where((m) => m.departamento == _selectedDepartment)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Equipo del Ministerio')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando equipo...')
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : Column(
                  children: [
                    if (_departments.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: DropdownButtonFormField<String>(
                          value: _selectedDepartment,
                          decoration: const InputDecoration(
                            labelText: 'Filtrar por departamento',
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Todos los departamentos'),
                            ),
                            ..._departments.map((dept) => DropdownMenuItem(
                                  value: dept,
                                  child: Text(dept),
                                )),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedDepartment = value;
                            });
                          },
                        ),
                      ),
                    Expanded(
                      child: _filteredMembers.isEmpty
                          ? const Center(
                              child:
                                  Text('No hay miembros en este departamento'))
                          : ListView.builder(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: _filteredMembers.length,
                              itemBuilder: (context, index) {
                                final miembro = _filteredMembers[index];
                                return Card(
                                  elevation: 4,
                                  margin: const EdgeInsets.only(bottom: 16.0),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 25,
                                      backgroundImage: NetworkImage(
                                        Helpers.getImageUrl(miembro.foto),
                                      ),
                                      onBackgroundImageError:
                                          (exception, stackTrace) =>
                                              const Icon(Icons.person),
                                    ),
                                    title: Text(
                                      miembro.nombre,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(miembro.cargo),
                                        Text(miembro.departamento),
                                      ],
                                    ),
                                    onTap: () {
                                      _showMemberDetails(miembro);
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

  void _showMemberDetails(Miembro miembro) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(miembro.nombre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(
                  Helpers.getImageUrl(miembro.foto),
                ),
                onBackgroundImageError: (exception, stackTrace) =>
                    const Icon(Icons.person, size: 60),
              ),
              const SizedBox(height: 16),
              Text(
                miembro.cargo,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                miembro.departamento,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              if (miembro.biografia.isNotEmpty)
                Text(
                  miembro.biografia,
                  style: const TextStyle(fontSize: 14),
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
