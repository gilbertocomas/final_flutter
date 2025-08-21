import 'package:flutter/material.dart';
import 'package:proyecto_final/models/reporte_model.dart';
import 'package:proyecto_final/utils/helpers.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ReportDetailScreen extends StatelessWidget {
  final Reporte reporte;

  const ReportDetailScreen({super.key, required this.reporte});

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
      appBar: AppBar(title: const Text('Detalles del Reporte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  reporte.titulo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(
                    _getStatusText(reporte.estado),
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                  backgroundColor: _getStatusColor(reporte.estado),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Código: ${reporte.codigo}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            Text(
              'Fecha: ${Helpers.formatDateTime(reporte.fecha)}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Descripción:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              reporte.descripcion,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 16),
            if (reporte.foto.isNotEmpty) ...[
              const Text(
                'Evidencia fotográfica:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              CachedNetworkImage(
                imageUrl: Helpers.getImageUrl(reporte.foto),
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.photo),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Ubicación:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Latitud: ${reporte.latitud}'),
            Text('Longitud: ${reporte.longitud}'),
            const SizedBox(height: 16),
            if (reporte.comentarioMinisterio != null &&
                reporte.comentarioMinisterio!.isNotEmpty) ...[
              const Text(
                'Comentario del Ministerio:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.green),
                ),
                child: Text(
                  reporte.comentarioMinisterio!,
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.justify,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
