import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:math';

class Numeros_Home extends StatefulWidget {
  @override
  _Numeros_HomeState createState() => _Numeros_HomeState();
}

class _Numeros_HomeState extends State<Numeros_Home>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();
  late AnimationController _bounceController;

  final List<ActivityData> activities = [
    ActivityData(
      title: 'Unir Líneas',
      subtitle: 'Conecta los números',
      icon: Icons.timeline,
      color: Colors.pink,
      route: 'numeros_unelineas',
    ),
    ActivityData(
      title: 'Sonidos',
      subtitle: 'Escucha y aprende los números',
      icon: Icons.volume_up,
      color: Colors.teal,
      route: 'numeros_sonido',
    ),
    ActivityData(
      title: 'Escritura',
      subtitle: 'Practica escribir los números',
      icon: Icons.edit,
      color: Colors.amber,
      route: 'numeros_escritura',
    ),
    ActivityData(
      title: 'Contar',
      subtitle: 'Aprende a contar',
      icon: Icons.exposure,
      color: Colors.blue,
      route: 'numeros_contar',
    ),
    ActivityData(
      title: 'Selección',
      subtitle: 'Selecciona los números correctos',
      icon: Icons.check_circle,
      color: Color(0xFF48E8F7),
      route: 'seleccion3x3numeros',
    ),
    ActivityData(
      title: 'Arrastrar',
      subtitle: 'Arrastra y suelta',
      icon: Icons.drag_handle,
      color: Color(0xFF1CCD30),
      route: 'numeros_dragdrop',
    ),
  ];

  @override
  void initState() {
    super.initState();
    initTts();
    _bounceController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  void initTts() async {
    await flutterTts.setLanguage("es-MX");
    await flutterTts.setSpeechRate(0.8);
    await flutterTts.setPitch(1.2);
  }

  void _playWelcomeAudio() async {
    await flutterTts.speak("¡Hola! Elige una actividad para aprender los números");
  }

  @override
  void dispose() {
    flutterTts.stop();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF9C27B0),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _buildHorizontalPath(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  '¡Aprende los Números!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Elige una actividad para comenzar',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.volume_up, color: Colors.white, size: 28),
            onPressed: _playWelcomeAudio,
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalPath() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(activities.length * 2 - 1, (index) {
          if (index.isOdd) {
            // Conector entre actividades
            return _buildConnector();
          } else {
            // Actividad
            final activityIndex = index ~/ 2;
            return _buildActivityButton(activityIndex);
          }
        }),
      ),
    );
  }

  Widget _buildConnector() {
    return Container(
      width: 80,
      height: 6,
      margin: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Color(0xFFFFC800),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildActivityButton(int activityIndex) {
    final activity = activities[activityIndex];
    
    // Alternar posición vertical
    double verticalOffset = 0;
    if (activityIndex % 2 == 1) {
      verticalOffset = 60;
    }

    return Transform.translate(
      offset: Offset(0, verticalOffset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _navigateToActivity(activityIndex),
            child: AnimatedBuilder(
              animation: _bounceController,
              builder: (context, child) {
                double bounceValue = sin(_bounceController.value * 2 * pi) * 10;
                return Transform.translate(
                  offset: Offset(0, bounceValue),
                  child: _buildActivityCircle(activity),
                );
              },
            ),
          ),
          SizedBox(height: 15),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              activity.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: activity.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCircle(ActivityData activity) {
    return Container(
      width: 110,
      height: 110,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Sombra inferior
          Positioned(
            bottom: -8,
            left: 0,
            right: 0,
            child: Container(
              height: 15,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(60),
              ),
            ),
          ),
          // Círculo principal
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: activity.color,
                width: 7,
              ),
              boxShadow: [
                BoxShadow(
                  color: _darkenColor(activity.color, 0.3),
                  offset: Offset(0, 7),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                activity.icon,
                size: 50,
                color: activity.color,
              ),
            ),
          ),
          // Badge de subtítulo
          Positioned(
            bottom: -12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  activity.subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: activity.color,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  void _navigateToActivity(int activityIndex) async {
    final activity = activities[activityIndex];
    
    // Reproducir audio según la actividad
    switch (activity.route) {
      case 'numeros_unelineas':
        await flutterTts.speak("Vamos a unir líneas con los números");
        break;
      case 'numeros_sonido':
        await flutterTts.speak("Vamos a escuchar los sonidos de los números");
        break;
      case 'numeros_escritura':
        await flutterTts.speak("Vamos a practicar escribir los números");
        break;
      case 'numeros_contar':
        await flutterTts.speak("Vamos a aprender a contar");
        break;
      case 'seleccion3x3numeros':
        await flutterTts.speak("Selecciona numeros");
        break;
      case 'numeros_dragdrop':
        await flutterTts.speak("Arrastra y suelta ");
        break;
    }

    Navigator.pushNamed(context, activity.route);
    print("Navegando a: ${activity.route}");
  }
}

class ActivityData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  ActivityData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}