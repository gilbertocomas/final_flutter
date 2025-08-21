import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart';

class CustomDrawer extends StatelessWidget {
  final bool isLoggedIn;

  const CustomDrawer({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Encabezado del drawer
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.green[700],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo_ministerio.png',
                  height: 60,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Ministerio de Medio Ambiente',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isLoggedIn ? 'Usuario Conectado' : 'Usuario Invitado',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // SECCIONES PÚBLICAS (siempre visibles)
          _buildListTile(
            context,
            icon: Icons.home,
            title: 'Inicio',
            onTap: () => Navigator.pushReplacementNamed(context, '/home'),
          ),
          _buildListTile(
            context,
            icon: Icons.info,
            title: 'Sobre Nosotros',
            onTap: () => Navigator.pushNamed(context, '/about'),
          ),
          _buildListTile(
            context,
            icon: Icons.construction,
            title: 'Servicios',
            onTap: () => Navigator.pushNamed(context, '/services'),
          ),
          _buildListTile(
            context,
            icon: Icons.newspaper,
            title: 'Noticias',
            onTap: () => Navigator.pushNamed(context, '/news'),
          ),
          _buildListTile(
            context,
            icon: Icons.video_library,
            title: 'Videos Educativos',
            onTap: () => Navigator.pushNamed(context, '/videos'),
          ),
          _buildListTile(
            context,
            icon: Icons.forest,
            title: 'Áreas Protegidas',
            onTap: () => Navigator.pushNamed(context, '/protected-areas'),
          ),
          _buildListTile(
            context,
            icon: Icons.map,
            title: 'Mapa de Áreas',
            onTap: () => Navigator.pushNamed(context, '/protected-areas-map'),
          ),
          _buildListTile(
            context,
            icon: Icons.eco,
            title: 'Medidas Ambientales',
            onTap: () => Navigator.pushNamed(context, '/measures'),
          ),
          _buildListTile(
            context,
            icon: Icons.people,
            title: 'Equipo',
            onTap: () => Navigator.pushNamed(context, '/team'),
          ),
          _buildListTile(
            context,
            icon: Icons.volunteer_activism,
            title: 'Voluntariado',
            onTap: () => Navigator.pushNamed(context, '/volunteer'),
          ),
          _buildListTile(
            context,
            icon: Icons.code,
            title: 'Desarrolladores',
            onTap: () => Navigator.pushNamed(context, '/developers'),
          ),

          // SECCIONES PROTEGIDAS (solo con login)
          if (isLoggedIn) ...[
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Secciones Protegidas',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            _buildListTile(
              context,
              icon: Icons.gavel,
              title: 'Normativas',
              onTap: () => Navigator.pushNamed(context, '/regulations'),
            ),
            _buildListTile(
              context,
              icon: Icons.report,
              title: 'Reportar Daño',
              onTap: () => Navigator.pushNamed(context, '/report-damage'),
            ),
            _buildListTile(
              context,
              icon: Icons.list,
              title: 'Mis Reportes',
              onTap: () => Navigator.pushNamed(context, '/my-reports'),
            ),
            _buildListTile(
              context,
              icon: Icons.map,
              title: 'Mapa de Reportes',
              onTap: () => Navigator.pushNamed(context, '/reports-map'),
            ),
            _buildListTile(
              context,
              icon: Icons.lock,
              title: 'Cambiar Contraseña',
              onTap: () => Navigator.pushNamed(context, '/change-password'),
            ),
          ],

          const Divider(),
          isLoggedIn
              ? _buildListTile(
                  context,
                  icon: Icons.logout,
                  title: 'Cerrar Sesión',
                  onTap: () async {
                    await AuthService.logout();
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                )
              : _buildListTile(
                  context,
                  icon: Icons.login,
                  title: 'Iniciar Sesión',
                  onTap: () => Navigator.pushNamed(context, '/login'),
                ),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context,
      {required IconData icon,
      required String title,
      required Function onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.green[700]),
      title: Text(title),
      onTap: () => onTap(),
    );
  }
}
