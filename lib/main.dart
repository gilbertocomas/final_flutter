import 'package:flutter/material.dart';
import 'package:proyecto_final/screens/auth/reset_password_screen.dart';
import 'package:proyecto_final/screens/protected/my_reports_screen.dart';
import 'package:proyecto_final/screens/protected/regulations_screen.dart';
import 'package:proyecto_final/screens/protected/report_damage_screen.dart';
import 'package:proyecto_final/screens/protected/report_detail_screen.dart';
import 'package:proyecto_final/screens/protected/reports_map_screen.dart';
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
import 'package:proyecto_final/screens/auth/login_screen.dart';
import 'package:proyecto_final/screens/public/home_screen.dart'; // Asegúrate de importar HomeScreen
import 'package:proyecto_final/models/reporte_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');

  runApp(MyApp(isLoggedIn: token != null));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ministerio de Medio Ambiente RD',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomeScreen(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          // Rutas Públicas
          case '/home':
            return MaterialPageRoute(builder: (context) => const HomeScreen());
          case '/about':
            return MaterialPageRoute(builder: (context) => const AboutScreen());
          case '/services':
            return MaterialPageRoute(
                builder: (context) => const ServicesScreen());
          case '/news':
            return MaterialPageRoute(builder: (context) => const NewsScreen());
          case '/videos':
            return MaterialPageRoute(
                builder: (context) => const VideosScreen());
          case '/protected-areas':
            return MaterialPageRoute(
                builder: (context) => const ProtectedAreasScreen());
          case '/protected-areas-map':
            return MaterialPageRoute(
                builder: (context) => const ProtectedAreasMap());
          case '/measures':
            return MaterialPageRoute(
                builder: (context) => const MeasuresScreen());
          case '/team':
            return MaterialPageRoute(builder: (context) => const TeamScreen());
          case '/volunteer':
            return MaterialPageRoute(
                builder: (context) => const VolunteerScreen());
          case '/developers':
            return MaterialPageRoute(
                builder: (context) => const DevelopersScreen());

          // Rutas de Autenticación
          case '/login':
            return MaterialPageRoute(builder: (context) => const LoginScreen());
          // case '/register':
          //   return MaterialPageRoute(builder: (context) => const RegisterScreen());
          // case '/recover-password':
          //   return MaterialPageRoute(builder: (context) => const RecoverPasswordScreen());

          // Rutas Protegidas (requieren autenticación)
          case '/reset-password':
            final email = settings.arguments as String;
            return MaterialPageRoute(
              builder: (context) => ResetPasswordScreen(email: email),
            );
          case '/my-reports':
            return MaterialPageRoute(
                builder: (context) => const MyReportsScreen());
          case '/report-damage':
            return MaterialPageRoute(
                builder: (context) => const ReportDamageScreen());
          case '/report-detail':
            final reporte = settings.arguments as Reporte;
            return MaterialPageRoute(
                builder: (context) => ReportDetailScreen(reporte: reporte));
          case '/reports-map':
            return MaterialPageRoute(
                builder: (context) => const ReportsMapScreen());
          case '/regulations':
            return MaterialPageRoute(
                builder: (context) => const RegulationsScreen());
          // case '/profile':
          //   return MaterialPageRoute(builder: (context) => const ProfileScreen());

          default:
            return MaterialPageRoute(builder: (context) => const HomeScreen());
        }
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
