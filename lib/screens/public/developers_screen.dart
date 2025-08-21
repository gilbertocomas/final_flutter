import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DevelopersScreen extends StatelessWidget {
  const DevelopersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Equipo de Desarrollo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Desarrolladores del Proyecto',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildDeveloperCard(
              name: 'Juan Pérez',
              photo: 'assets/images/dev1.jpg',
              id: '2021-0001',
              phone: '809-555-1234',
              telegram: 'juanperez',
            ),
            const SizedBox(height: 16),
            _buildDeveloperCard(
              name: 'María García',
              photo: 'assets/images/dev2.jpg',
              id: '2021-0002',
              phone: '809-555-5678',
              telegram: 'mariagarcia',
            ),
            const SizedBox(height: 16),
            _buildDeveloperCard(
              name: 'Carlos Rodríguez',
              photo: 'assets/images/dev3.jpg',
              id: '2021-0003',
              phone: '809-555-9012',
              telegram: 'carlosrod',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeveloperCard({
    required String name,
    required String photo,
    required String id,
    required String phone,
    required String telegram,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: AssetImage(photo),
              onBackgroundImageError: (exception, stackTrace) =>
                  const Icon(Icons.person, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Matrícula: $id'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.phone),
                  onPressed: () => _makePhoneCall(phone),
                ),
                IconButton(
                  icon: const Icon(Icons.message),
                  onPressed: () => _openTelegram(telegram),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _openTelegram(String username) async {
    final Uri launchUri = Uri(
      scheme: 'tg',
      path: 'resolve',
      queryParameters: {'domain': username},
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      final webUri = Uri.parse('https://t.me/$username');
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri);
      }
    }
  }
}
