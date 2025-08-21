import 'package:flutter/material.dart';
import 'package:proyecto_final/screens/auth/login_screen.dart';
import 'package:proyecto_final/screens/public/about_screen.dart';
import 'package:proyecto_final/screens/public/developers_screen.dart';
import 'package:proyecto_final/screens/public/measures_screen.dart';
import 'package:proyecto_final/screens/public/news_screen.dart';
import 'package:proyecto_final/screens/public/protected_areas_map.dart';
import 'package:proyecto_final/screens/public/protected_areas_screen.dart';
import 'package:proyecto_final/screens/public/services_screen.dart';
import 'package:proyecto_final/screens/public/team_screen.dart';
import 'package:proyecto_final/screens/public/videos_screen.dart';
import 'package:proyecto_final/screens/public/volunteer_screen.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:proyecto_final/widgets/custom_appbar.dart';
import 'package:proyecto_final/widgets/custom_drawer.dart';
import 'package:proyecto_final/widgets/image_slider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  List<Widget>? _screens;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    // No inicializar screens aquí porque necesitan context
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Inicializar screens aquí, después de que el widget esté montado
    _initializeScreens();
  }

  Future<void> _checkLoginStatus() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    setState(() {
      _isLoggedIn = isLoggedIn;
    });
  }

  void _initializeScreens() {
    _screens = [
      _buildHomeContent(),
      const ServicesScreen(),
      const NewsScreen(),
      const VideosScreen(),
      const ProtectedAreasScreen(),
      const MeasuresScreen(),
      const TeamScreen(),
      const VolunteerScreen(),
      const DevelopersScreen(),
    ];
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const ImageSlider(),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenido al Ministerio de Medio Ambiente',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.green[800],
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  icon: Icons.eco,
                  title: 'Protección Ambiental',
                  description:
                      'Contribuye a la protección y conservación de nuestros recursos naturales',
                ),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  icon: Icons.newspaper,
                  title: 'Noticias Actualizadas',
                  description:
                      'Mantente informado sobre las últimas noticias ambientales',
                ),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  icon: Icons.map,
                  title: 'Áreas Protegidas',
                  description: 'Conoce y visita nuestras áreas protegidas',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
      {required IconData icon,
      required String title,
      required String description}) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.green),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Asegurarse de que las pantallas estén inicializadas
    if (_screens == null) {
      _initializeScreens();
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Medio Ambiente RD',
        actions: [
          _isLoggedIn
              ? IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    await AuthService.logout();
                    setState(() {
                      _isLoggedIn = false;
                    });
                  },
                )
              : IconButton(
                  icon: const Icon(Icons.login),
                  onPressed: () {
                    Navigator.pushNamed(context, '/login').then((_) {
                      _checkLoginStatus(); // Actualizar estado después de login
                    });
                  },
                ),
        ],
      ),
      drawer: CustomDrawer(isLoggedIn: _isLoggedIn),
      body: _screens![_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.construction),
            label: 'Servicios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.newspaper),
            label: 'Noticias',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library),
            label: 'Videos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.forest),
            label: 'Áreas',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green[800],
        onTap: _onItemTapped,
      ),
    );
  }
}
