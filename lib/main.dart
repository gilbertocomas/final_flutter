import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:proyecto_final/models/area_protegida_model.dart';
import 'package:proyecto_final/models/reporte_model.dart';
import 'package:proyecto_final/screens/auth/change_password_screen.dart';
import 'package:proyecto_final/screens/auth/login_screen.dart';
import 'package:proyecto_final/screens/auth/recover_password_screen.dart';
import 'package:proyecto_final/screens/auth/register_screen.dart';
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
import 'package:proyecto_final/screens/public/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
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
      initialRoute: isLoggedIn ? '/home' : '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/recover-password': (context) => const RecoverPasswordScreen(),
        '/reset-password': (context) => ResetPasswordScreen(
              email: ModalRoute.of(context)!.settings.arguments as String,
            ),
        '/change-password': (context) => const ChangePasswordScreen(),
        '/home': (context) => const HomeScreen(),
        '/about': (context) => const AboutScreen(),
        '/services': (context) => const ServicesScreen(),
        '/news': (context) => const NewsScreen(),
        '/videos': (context) => const VideosScreen(),
        '/protected-areas': (context) => const ProtectedAreasScreen(),
        '/protected-areas-map': (context) => ProtectedAreasMap(
              selectedArea:
                  ModalRoute.of(context)?.settings.arguments as AreaProtegida?,
            ),
        '/measures': (context) => const MeasuresScreen(),
        '/team': (context) => const TeamScreen(),
        '/volunteer': (context) => const VolunteerScreen(),
        '/developers': (context) => const DevelopersScreen(),
        '/regulations': (context) => const RegulationsScreen(),
        '/report-damage': (context) => const ReportDamageScreen(),
        '/my-reports': (context) => const MyReportsScreen(),
        '/report-detail': (context) => ReportDetailScreen(
              reporte: ModalRoute.of(context)!.settings.arguments as Reporte,
            ),
        '/reports-map': (context) => const ReportsMapScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
