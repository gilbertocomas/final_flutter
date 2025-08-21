import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:proyecto_final/services/api_service.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:proyecto_final/utils/validators.dart';
import 'package:proyecto_final/widgets/loading_indicator.dart';

class ReportDamageScreen extends StatefulWidget {
  const ReportDamageScreen({super.key});

  @override
  _ReportDamageScreenState createState() => _ReportDamageScreenState();
}

class _ReportDamageScreenState extends State<ReportDamageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  XFile? _selectedImage;
  double? _latitude;
  double? _longitude;
  bool _isLoading = false;
  bool _isGettingLocation = false;

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _isGettingLocation = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ubicación obtenida exitosamente')),
      );
    } catch (e) {
      setState(() => _isGettingLocation = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al obtener ubicación: $e')),
      );
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  Future<void> _submitReport() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, seleccione una imagen')),
        );
        return;
      }

      if (_latitude == null || _longitude == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, obtenga la ubicación')),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final imageBase64 = await Helpers.imageToBase64(_selectedImage);

        if (imageBase64 == null) {
          throw Exception('Error al procesar la imagen');
        }

        final reportData = {
          'titulo': _titleController.text.trim(),
          'descripcion': _descriptionController.text.trim(),
          'foto': imageBase64,
          'latitud': _latitude,
          'longitud': _longitude,
        };

        await ApiService.post('/reportes', reportData);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reporte enviado exitosamente')),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar Daño Ambiental')),
      body: _isLoading
          ? const LoadingIndicator(message: 'Enviando reporte...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Título del reporte',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) =>
                          Validators.validateRequired(value, 'título'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 5,
                      validator: (value) =>
                          Validators.validateRequired(value, 'descripción'),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Evidencia fotográfica:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _pickImage,
                          child: const Text('Galeria'),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: _takePhoto,
                          child: const Text('Cámara'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_selectedImage != null)
                      Image.file(
                        File(_selectedImage!.path),
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    const SizedBox(height: 24),
                    const Text(
                      'Ubicación:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _isGettingLocation
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: _getCurrentLocation,
                            child: const Text('Obtener Ubicación Actual'),
                          ),
                    const SizedBox(height: 16),
                    if (_latitude != null && _longitude != null)
                      Text(
                        'Latitud: $_latitude\nLongitud: $_longitude',
                        style: const TextStyle(fontSize: 14),
                      ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitReport,
                        child: const Text('Enviar Reporte'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
