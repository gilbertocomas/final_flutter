import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  _AboutScreenState createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late VideoPlayerController _videoController;
  late ChewieController _chewieController;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.network(
        'https://adamix.net/medioambiente/videos/ministerio.mp4');
    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: false,
      looping: false,
      allowFullScreen: true,
    );
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre Nosotros')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Historia del Ministerio',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'El Ministerio de Medio Ambiente y Recursos Naturales es la institución '
              'rectora de la gestión del medio ambiente, los ecosistemas y los recursos '
              'naturales para que cumplan con la función de ser el sustento de la sociedad '
              'mediante su gestión sostenible, contribuyendo al desarrollo presente y '
              'futuro del territorio dominicano.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 24),
            const Text(
              'Nuestra Misión',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Regular y gestionar el medio ambiente y los recursos naturales '
              'de la República Dominicana, promoviendo y fomentando su uso '
              'sostenible, con la participación activa de la sociedad, para '
              'contribuir al desarrollo presente y futuro del país.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 24),
            const Text(
              'Nuestra Visión',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Ser la institución rectora de la gestión ambiental del país, '
              'reconocida por su eficiencia, transparencia y liderazgo en la '
              'protección y uso sostenible de los recursos naturales, con la '
              'participación activa de la sociedad, contribuyendo al desarrollo '
              'sostenible de la República Dominicana.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 24),
            const Text(
              'Video Institucional',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Chewie(controller: _chewieController),
            ),
          ],
        ),
      ),
    );
  }
}
