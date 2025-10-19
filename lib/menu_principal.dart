import 'package:flutter/material.dart';

class MenuPrincipal extends StatelessWidget {
  const MenuPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1CB0F6),
        elevation: 0,
        title: const Text(
          'Selecciona un Módulo',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
         
            
            // Scroll horizontal de módulos
            SizedBox(
              height: 200,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 40),
                children: [
                  _buildModuleCard(
                    context: context,
                    title: 'Grafomotricidad',
                    icon: Icons.edit,
                    color: const Color(0xFF58CC02),
                    routeName: 'lobby_grafomotricidad',
                  ),
                  const SizedBox(width: 30),
                  _buildModuleCard(
                    context: context,
                    title: 'Alfanumérico',
                    icon: Icons.abc,
                    color: const Color(0xFFFF9600),
                    routeName: 'lobby_alfanumerico',
                  ),
                  const SizedBox(width: 30),
                  _buildModuleCard(
                    context: context,
                    title: 'Toca y Aprende',
                    icon: Icons.touch_app,
                    color: const Color(0xFF1CB0F6),
                    routeName: 'homeontapalfanumerico',
                  ),
                  const SizedBox(width: 30),
                  _buildModuleCard(
                    context: context,
                    title: 'Álbum Familiar',
                    icon: Icons.photo_album,
                    color: const Color(0xFFFF4B91),
                    routeName: 'album_familiar',
                  ),
                  const SizedBox(width: 30),
                  _buildModuleCard(
                    context: context,
                    title: 'Prueba Tu Sabiduría',
                    icon: Icons.psychology,
                    color: const Color(0xFF9C27B0),
                    routeName: 'menu_practica',
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Indicador de deslizamiento
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_back_ios, color: Colors.grey, size: 20),
                SizedBox(width: 10),
                Text(
                  'Desliza para ver más módulos',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(width: 10),
                Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required String routeName,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, routeName);
      },
      child: Container(
        width: 280,
        height: 180,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 5),
              const Text(
                'Toca para empezar',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}