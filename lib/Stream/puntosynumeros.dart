import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// MAIN - PUNTO DE ENTRADA
// ============================================
void main() {
  runApp(NumberLearningApp());
}

class NumberLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende Números',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: 'level_selection',
      routes: {
        'level_selection': (context) => LevelSelectionScreen(),
        'n_0': (context) => NumberActivity(number: 0),
        'n_1': (context) => NumberActivity(number: 1),
        'n_2': (context) => NumberActivity(number: 2),
        'n_3': (context) => NumberActivity(number: 3),
        'n_4': (context) => NumberActivity(number: 4),
        'n_5': (context) => NumberActivity(number: 5),
        'n_6': (context) => NumberActivity(number: 6),
        'n_7': (context) => NumberActivity(number: 7),
        'n_8': (context) => NumberActivity(number: 8),
        'n_9': (context) => NumberActivity(number: 9),
      },
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN DE NIVELES (NUEVO DISEÑO)
// ============================================
class LevelSelectionScreen extends StatefulWidget {
  @override
  _LevelSelectionScreenState createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  Set<int> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  bool showCompleteMsg = false;
  Map<String, dynamic>? lastCompleted;
  final int totalLevels = 10;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      completedLevels = (prefs.getStringList('completed_levels') ?? [])
          .map((e) => int.parse(e))
          .toSet();

      // Calcular el nivel actual basado en los completados
      if (completedLevels.isEmpty) {
        currentLevel = 0;
      } else {
        // Encontrar el primer nivel no completado
        for (int i = 0; i < totalLevels; i++) {
          if (!completedLevels.contains(i)) {
            currentLevel = i;
            break;
          }
        }
        // Si todos están completados
        if (completedLevels.length == totalLevels) {
          currentLevel = totalLevels - 1;
        }
      }

      isLoading = false;
    });
  }

  Map<String, int> getPosition(int index) {
    final row = index ~/ 5;
    final col = index % 5;
    final isEvenRow = row % 2 == 0;
    final x = isEvenRow ? col : (4 - col);
    return {'x': x, 'y': row};
  }

  BoxDecoration getLevelDecoration(int levelId) {
    final isActive = levelId == currentLevel;
    final isCompleted = completedLevels.contains(levelId);
    final isLocked = levelId > currentLevel;

    if (isLocked) {
      return BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFC4C6CA),
            offset: Offset(4, 4),
            blurRadius: 8,
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.white,
            offset: Offset(-4, -4),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      );
    }

    if (isActive) {
      return BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          const BoxShadow(
            color: Color(0xFFC4C6CA),
            offset: Offset(8, 8),
            blurRadius: 16,
          ),
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-8, -8),
            blurRadius: 16,
          ),
          BoxShadow(
            color: const Color(0xFFFBBF24).withOpacity(0.5),
            blurRadius: 20,
          ),
        ],
      );
    }

    if (isCompleted) {
      return BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10B981), Color(0xFF059669)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFC4C6CA),
            offset: Offset(8, 8),
            blurRadius: 16,
          ),
          BoxShadow(
            color: Colors.white,
            offset: Offset(-8, -8),
            blurRadius: 16,
          ),
        ],
      );
    }

    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEC4899), Color(0xFFDB2777)],
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0xFFC4C6CA),
          offset: Offset(8, 8),
          blurRadius: 16,
        ),
        BoxShadow(
          color: Colors.white,
          offset: Offset(-8, -8),
          blurRadius: 16,
        ),
      ],
    );
  }

  void handleLevelClick(int levelId) {
    if (levelId <= currentLevel) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushNamed('n_$levelId').then((_) {
        _loadProgress(); // Recargar progreso al volver
      });
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Completa el nivel ${levelId - 1} primero!'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey[200],
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFEC4899),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFFC4C6CA),
                          offset: Offset(12, 12),
                          blurRadius: 24,
                        ),
                        BoxShadow(
                          color: Colors.white,
                          offset: Offset(-12, -12),
                          blurRadius: 24,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          '🎨 Aprende Números 🎨',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF374151),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.emoji_events, color: Color(0xFF6B7280)),
                            const SizedBox(width: 8),
                            Text(
                              'Nivel Actual: $currentLevel',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.auto_awesome, color: Color(0xFF6B7280)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Level Map
                  Container(
                    padding: const EdgeInsets.all(48),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFFC4C6CA),
                          offset: Offset(8, 8),
                          blurRadius: 16,
                        ),
                        BoxShadow(
                          color: Colors.white,
                          offset: Offset(-8, -8),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: SizedBox(
                      height: (totalLevels / 5).ceil() * 112.0,
                      width: 560,
                      child: CustomPaint(
                        painter: ConnectionPainter(completedLevels.toList(), getPosition),
                        child: Stack(
                          children: List.generate(totalLevels, (index) {
                            final levelId = index;
                            final pos = getPosition(index);
                            final isLocked = levelId > currentLevel;
                            final isCompleted = completedLevels.contains(levelId);

                            return Positioned(
                              left: pos['x']! * 112.0,
                              top: pos['y']! * 112.0,
                              child: GestureDetector(
                                onTap: () => handleLevelClick(levelId),
                                child: SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: Stack(
                                    children: [
                                      Container(
                                        decoration: getLevelDecoration(levelId),
                                        child: Center(
                                          child: isLocked
                                              ? const Icon(
                                                  Icons.lock,
                                                  size: 32,
                                                  color: Color(0xFF9CA3AF),
                                                )
                                              : Text(
                                                  '$levelId',
                                                  style: const TextStyle(
                                                    fontSize: 28,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      if (isCompleted && !isLocked)
                                        Positioned(
                                          top: -8,
                                          left: 0,
                                          right: 0,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: const [
                                              Icon(
                                                Icons.star,
                                                color: Color(0xFFFCD34D),
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Instructions
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFFC4C6CA),
                          offset: Offset(8, 8),
                          blurRadius: 16,
                        ),
                        BoxShadow(
                          color: Colors.white,
                          offset: Offset(-8, -8),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        Text(
                          '🎮 Haz clic en un nivel para jugarlo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Completa niveles para desbloquear los siguientes',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConnectionPainter extends CustomPainter {
  final List<int> completedLevels;
  final Map<String, int> Function(int) getPosition;

  ConnectionPainter(this.completedLevels, this.getPosition);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 9; i++) {
      final start = getPosition(i);
      final end = getPosition(i + 1);
      final isCompleted = completedLevels.contains(i);

      final startX = start['x']! * 112.0 + 40;
      final startY = start['y']! * 112.0 + 40;
      final endX = end['x']! * 112.0 + 40;
      final endY = end['y']! * 112.0 + 40;

      final paint = Paint()
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;

      if (isCompleted) {
        paint.shader = const LinearGradient(
          colors: [
            Color(0xFF06B6D4),
            Color(0xFF3B82F6),
            Color(0xFF8B5CF6),
            Color(0xFFEC4899),
          ],
        ).createShader(Rect.fromPoints(
          Offset(startX, startY),
          Offset(endX, endY),
        ));
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      } else {
        paint.color = const Color(0xFFD1D5DB);
      }

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ============================================
// LEVEL MANAGER CON PERSISTENCIA
// ============================================
class LevelManager {
  static Future<void> completeActivity(String activityName) async {
    print('✅ Actividad completada: $activityName');
    final prefs = await SharedPreferences.getInstance();
    final numberStr = activityName.replaceAll('n_', '');
    final number = int.parse(numberStr);

    List<String> completed = prefs.getStringList('completed_levels') ?? [];
    if (!completed.contains(numberStr)) {
      completed.add(numberStr);
      await prefs.setStringList('completed_levels', completed);
    }
  }

  static Future<String?> getNextActivity(int currentNumber) async {
    if (currentNumber < 9) {
      return 'n_${currentNumber + 1}';
    }
    return null;
  }
}

// ============================================
// SIMULACIÓN DE ACTIVITY WRAPPER (si no existe)
// ============================================
class ActivityWrapper extends StatelessWidget {
  final String activityName;
  final Widget child;

  const ActivityWrapper({
    Key? key,
    required this.activityName,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

// ============================================
// CONFIGURACIÓN DE NÚMEROS
// ============================================
class NumberConfig {
  final int number;
  final int totalPoints;
  final List<Color> gradientColors;
  final List<Offset> Function(int totalPoints) calculatePoints;
  final void Function(Canvas canvas, Size size, Paint guidePaint) drawGuide;

  NumberConfig({
    required this.number,
    required this.totalPoints,
    required this.gradientColors,
    required this.calculatePoints,
    required this.drawGuide,
  });

  static final Map<int, NumberConfig> configs = {
    0: NumberConfig(
      number: 0,
      totalPoints: 24,
      gradientColors: [Colors.indigo[200]!, Colors.cyan[100]!],
      calculatePoints: _calculate0Points,
      drawGuide: _drawGuide0,
    ),
    1: NumberConfig(
      number: 1,
      totalPoints: 20,
      gradientColors: [Colors.green[200]!, Colors.teal[100]!],
      calculatePoints: _calculate1Points,
      drawGuide: _drawGuide1,
    ),
    2: NumberConfig(
      number: 2,
      totalPoints: 25,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculate2Points,
      drawGuide: _drawGuide2,
    ),
    3: NumberConfig(
      number: 3,
      totalPoints: 25,
      gradientColors: [Colors.orange[200]!, Colors.yellow[100]!],
      calculatePoints: _calculate3Points,
      drawGuide: _drawGuide3,
    ),
    4: NumberConfig(
      number: 4,
      totalPoints: 28,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculate4Points,
      drawGuide: _drawGuide4,
    ),
    5: NumberConfig(
      number: 5,
      totalPoints: 40,
      gradientColors: [Colors.pink[200]!, Colors.red[100]!],
      calculatePoints: _calculate5Points,
      drawGuide: _drawGuide5,
    ),
    6: NumberConfig(
      number: 6,
      totalPoints: 36,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculate6Points,
      drawGuide: _drawGuide6,
    ),
    7: NumberConfig(
      number: 7,
      totalPoints: 30,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculate7Points,
      drawGuide: _drawGuide7,
    ),
    8: NumberConfig(
      number: 8,
      totalPoints: 40,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculate8Points,
      drawGuide: _drawGuide8,
    ),
    9: NumberConfig(
      number: 9,
      totalPoints: 36,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculate9Points,
      drawGuide: _drawGuide9,
    ),
  };

  // ============================================
  // FUNCIONES DE CÁLCULO DE PUNTOS
  // ============================================

  static List<Offset> _calculate0Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);
    double radiusX = 60;
    double radiusY = 80;

    for (int i = 0; i < totalPoints; i++) {
      double angle = (2 * pi * i) / totalPoints;
      double x = center.dx + radiusX * cos(angle);
      double y = center.dy + radiusY * sin(angle);
      points.add(Offset(x, y));
    }
    return points;
  }

  static List<Offset> _calculate1Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);

    int diagonalPoints = 3;
    double diagonalStartX = center.dx - 30;
    double diagonalStartY = center.dy - 60;
    double diagonalEndX = center.dx;
    double diagonalEndY = center.dy - 80;

    for (int i = 0; i < diagonalPoints; i++) {
      double t = i / (diagonalPoints - 1);
      points.add(Offset(
        diagonalStartX + (diagonalEndX - diagonalStartX) * t,
        diagonalStartY + (diagonalEndY - diagonalStartY) * t
      ));
    }

    int verticalPoints = 12;
    double verticalX = center.dx;
    double verticalStartY = center.dy - 80;
    double verticalEndY = center.dy + 60;

    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(
        verticalX,
        verticalStartY + (verticalEndY - verticalStartY) * t
      ));
    }

    int horizontalPoints = totalPoints - diagonalPoints - verticalPoints;
    double horizontalStartX = center.dx - 40;
    double horizontalEndX = center.dx + 40;
    double horizontalY = center.dy + 60;

    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(
        horizontalStartX + (horizontalEndX - horizontalStartX) * t,
        horizontalY
      ));
    }

    return points;
  }

  static List<Offset> _calculate2Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);

    int parabolaPoints = 6;
    double startX = center.dx - 50;
    double endX = center.dx + 50;
    double topY = center.dy - 80;
    double curveDepth = 40;

    for (int i = 0; i < parabolaPoints; i++) {
      double t = i / (parabolaPoints - 1);
      double x = startX + (endX - startX) * t;
      double normalizedT = (t - 0.5) * 2;
      double y = topY + curveDepth * normalizedT * normalizedT;
      points.add(Offset(x, y));
    }

    int diagonalPoints = 9;
    double diagonalStartX = center.dx + 50;
    double diagonalStartY = topY + curveDepth;
    double diagonalEndX = center.dx - 60;
    double diagonalEndY = center.dy + 60;

    for (int i = 0; i < diagonalPoints; i++) {
      double t = i / (diagonalPoints - 1);
      points.add(Offset(
        diagonalStartX + (diagonalEndX - diagonalStartX) * t,
        diagonalStartY + (diagonalEndY - diagonalStartY) * t
      ));
    }

    int horizontalPoints = totalPoints - parabolaPoints - diagonalPoints;
    double horizontalStartX = center.dx - 60;
    double horizontalEndX = center.dx + 60;
    double horizontalY = center.dy + 60;

    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(
        horizontalStartX + (horizontalEndX - horizontalStartX) * t,
        horizontalY
      ));
    }

    return points;
  }

  static List<Offset> _calculate3Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);

    int horizontalPoints = 7;
    double startX = center.dx - 60;
    double endX = center.dx + 60;
    double topY = center.dy - 80;

    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(startX + (endX - startX) * t, topY));
    }

    int diagonalPoints = 8;
    double diagonalStartX = center.dx + 60;
    double diagonalStartY = center.dy - 80;
    double diagonalEndX = center.dx + 20;
    double diagonalEndY = center.dy - 10;

    for (int i = 0; i < diagonalPoints; i++) {
      double t = i / (diagonalPoints - 1);
      points.add(Offset(
        diagonalStartX + (diagonalEndX - diagonalStartX) * t,
        diagonalStartY + (diagonalEndY - diagonalStartY) * t
      ));
    }

    int circularPoints = totalPoints - horizontalPoints - diagonalPoints;
    double radius = 70;
    double startAngle = 0;
    double endAngle = pi;
    double rotationAngle = -35 * pi / 180;
    Offset circleCenter = Offset(center.dx - 10, center.dy + 50);

    for (int i = 0; i < circularPoints; i++) {
      double t = i / (circularPoints - 1);
      double angle = startAngle + (endAngle - startAngle) * t;

      double originalX = circleCenter.dx + cos(angle) * radius;
      double originalY = circleCenter.dy + sin(angle) * radius;

      double rotatedX = circleCenter.dx + (originalX - circleCenter.dx) * cos(rotationAngle) - (originalY - circleCenter.dy) * sin(rotationAngle);
      double rotatedY = circleCenter.dy + (originalX - circleCenter.dx) * sin(rotationAngle) + (originalY - circleCenter.dy) * cos(rotationAngle);

      points.add(Offset(rotatedX, rotatedY));
    }

    return points;
  }

  static List<Offset> _calculate4Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);
    final width = 150.0;
    final height = 200.0;

    int normalLeftPoints = totalPoints ~/ 3;
    int normalHorizontalPoints = totalPoints ~/ 3;
    int leftVerticalPoints = (normalLeftPoints * 0.8).round();
    int horizontalPoints = normalHorizontalPoints;
    int rightVerticalPoints = totalPoints - leftVerticalPoints - horizontalPoints;

    for (int i = 0; i < leftVerticalPoints; i++) {
      double t = i / (leftVerticalPoints - 1);
      points.add(Offset(
        center.dx - width/3,
        center.dy - height/2 + (height * 0.56) * t
      ));
    }

    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(
        center.dx - width/2 + width * t,
        center.dy + height/10
      ));
    }

    for (int i = 0; i < rightVerticalPoints; i++) {
      double t = i / (rightVerticalPoints - 1);
      points.add(Offset(
        center.dx + width/3,
        center.dy - height/6 + (height * 0.7 * 1.2) * t
      ));
    }

    return points;
  }

  static List<Offset> _calculate5Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);
    final width = 120.0;
    final height = 180.0;
    final circleRadius = 40.0 * 2.4;

    // Ajustar distribución para garantizar 40 puntos exactos
    int horizontalPoints = 6;  // Línea horizontal superior
    int verticalPoints = 6;     // Línea vertical izquierda
    int middlePoints = 3;       // Línea horizontal media
    int circlePoints = totalPoints - horizontalPoints - verticalPoints - middlePoints; // 25 puntos

    // Línea horizontal superior
    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(
        center.dx - width/2 + width * t,
        center.dy - height/2
      ));
    }

    // Línea vertical izquierda
    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(
        center.dx - width/2,
        center.dy - height/2 + (height/2) * t
      ));
    }

    // Línea horizontal media
    for (int i = 0; i < middlePoints; i++) {
      double t = i / (middlePoints - 1);
      points.add(Offset(
        center.dx - width/2 + (width/2 + 20) * t,
        center.dy
      ));
    }

    // Centro del círculo inferior
    final circleCenter = Offset(
      center.dx,
      center.dy + height/4 + 50
    );

    // Calcular ángulos de exclusión
    double startAngleGap = 3*pi/2 - pi/6 - (57 * pi / 180);
    double endAngleGap = 3*pi/2 + pi/6 - (57 * pi / 180);

    startAngleGap = startAngleGap % (2 * pi);
    if (startAngleGap < 0) startAngleGap += 2 * pi;

    endAngleGap = endAngleGap % (2 * pi);
    if (endAngleGap < 0) endAngleGap += 2 * pi;

    // Generar puntos del círculo distribuyéndolos uniformemente
    // pero solo en la zona visible (fuera del gap)
    double gapSize = (endAngleGap - startAngleGap + 2 * pi) % (2 * pi);
    double visibleArc = 2 * pi - gapSize;
    
    for (int i = 0; i < circlePoints; i++) {
      // Distribuir uniformemente en el arco visible
      double t = i / circlePoints;
      double angle = endAngleGap + t * visibleArc;
      angle = angle % (2 * pi);
      
      points.add(Offset(
        circleCenter.dx + circleRadius * cos(angle),
        circleCenter.dy + circleRadius * sin(angle)
      ));
    }

    return points;
  }

  static List<Offset> _calculate6Points(int totalPoints) {
    List<Offset> points = [];
    final centerX = 150.0 - 15.0;
    final centerY = 150.0;
    final center = Offset(centerX, centerY);
    final circleRadius = 60.0;
    final verticalLength = 160.0 * 1.16;
    final curveAmplitude = 45.0;

    int circlePoints = totalPoints * 2 ~/ 3;
    int curvePoints = totalPoints - circlePoints;
    curvePoints = curvePoints > 0 ? curvePoints : 1;
    circlePoints = circlePoints > 0 ? circlePoints : 1;

    for (int i = 0; i < curvePoints; i++) {
      double t = (curvePoints <= 1) ? 0.0 : i / (curvePoints - 1);
      double x = center.dx + curveAmplitude - (2 * curveAmplitude * t);
      double y = center.dy - verticalLength/2 + t * (verticalLength/2) - 30 * (1 - t) * t * 4;
      points.add(Offset(x, y));
    }

    for (int i = 0; i < circlePoints; i++) {
      double angle = (i * 2 * pi / circlePoints);
      points.add(Offset(
        center.dx + circleRadius * cos(angle),
        center.dy + verticalLength/4 + circleRadius * sin(angle)
      ));
    }

    return points;
  }

  static List<Offset> _calculate7Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);
    final width = 140.0;
    final height = 180.0;

    int horizontalPoints = totalPoints ~/ 3;
    int diagonalPoints = totalPoints - horizontalPoints;

    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(
        center.dx - width/2 + width * t,
        center.dy - height/2
      ));
    }

    for (int i = 0; i < diagonalPoints; i++) {
      double t = i / (diagonalPoints - 1);
      points.add(Offset(
        center.dx + width/2 - (width * 0.7) * t,
        center.dy - height/2 + height * t
      ));
    }

    return points;
  }

  static List<Offset> _calculate8Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);
    final topCircleRadius = 50.0;
    final bottomCircleRadius = topCircleRadius * 1.2;
    final verticalOffset = 90.0;

    int topCirclePoints = totalPoints ~/ 2;
    for (int i = 0; i < topCirclePoints; i++) {
      double angle = i * 2 * pi / topCirclePoints;
      points.add(Offset(
        center.dx + topCircleRadius * cos(angle),
        center.dy - 25 + topCircleRadius * sin(angle)
      ));
    }

    int bottomCirclePoints = totalPoints - topCirclePoints;
    for (int i = 0; i < bottomCirclePoints; i++) {
      double angle = i * 2 * pi / bottomCirclePoints;
      points.add(Offset(
        center.dx + bottomCircleRadius * cos(angle),
        center.dy + verticalOffset + bottomCircleRadius * sin(angle)
      ));
    }

    return points;
  }

  static List<Offset> _calculate9Points(int totalPoints) {
    List<Offset> points = [];
    final center = Offset(150, 150);
    final circleRadius = 60.0;
    final verticalLength = 160.0;

    int circlePoints = totalPoints ~/ 2;
    for (int i = 0; i < circlePoints; i++) {
      double angle = (i * 2 * pi / circlePoints) - pi/4;
      points.add(Offset(
        center.dx + circleRadius * cos(angle),
        center.dy - verticalLength/4 + circleRadius * sin(angle)
      ));
    }

    int linePoints = totalPoints - circlePoints;
    for (int i = 0; i < linePoints; i++) {
      double t = i / (linePoints - 1);
      points.add(Offset(
        center.dx + circleRadius - 5,
        center.dy - verticalLength/4 + t * verticalLength
      ));
    }

    return points;
  }

  // ============================================
  // FUNCIONES DE DIBUJO DE GUÍAS
  // ============================================

  static void _drawGuide0(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width/2, size.height/2);
    Rect ellipseRect = Rect.fromCenter(center: center, width: 120, height: 160);
    canvas.drawOval(ellipseRect, guidePaint);
  }

  static void _drawGuide1(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);

    Path path = Path();
    path.moveTo(center.dx - 30, center.dy - 60);
    path.lineTo(center.dx, center.dy - 80);
    path.lineTo(center.dx, center.dy + 60);
    path.moveTo(center.dx - 40, center.dy + 60);
    path.lineTo(center.dx + 40, center.dy + 60);

    canvas.drawPath(path, guidePaint);
  }

  static void _drawGuide2(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width/2, size.height/2);
    Path path = Path();
    path.moveTo(center.dx - 50, center.dy - 80);
    path.quadraticBezierTo(center.dx, center.dy - 40, center.dx + 50, center.dy - 80 + 40);
    path.lineTo(center.dx - 60, center.dy + 60);
    path.lineTo(center.dx + 60, center.dy + 60);
    canvas.drawPath(path, guidePaint);
  }

  static void _drawGuide3(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width/2, size.height/2);
    Path path = Path();
    path.moveTo(center.dx - 60, center.dy - 80);
    path.lineTo(center.dx + 60, center.dy - 80);
    path.lineTo(center.dx + 20, center.dy - 10);

    double rotationAngle = -35 * pi / 180;
    Offset circleCenter = Offset(center.dx - 10, center.dy + 50);
    double endX = circleCenter.dx - 70;
    double endY = circleCenter.dy;
    double rotatedEndX = circleCenter.dx + (endX - circleCenter.dx) * cos(rotationAngle) - (endY - circleCenter.dy) * sin(rotationAngle);
    double rotatedEndY = circleCenter.dy + (endX - circleCenter.dx) * sin(rotationAngle) + (endY - circleCenter.dy) * cos(rotationAngle);

    path.quadraticBezierTo(center.dx + 30, center.dy + 80, rotatedEndX, rotatedEndY);
    canvas.drawPath(path, guidePaint);
  }

  static void _drawGuide4(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final width = 150.0;
    final height = 200.0;

    canvas.drawLine(
      Offset(center.dx - width/3, center.dy - height/2),
      Offset(center.dx - width/3, center.dy - height/2 + (height * 0.56)),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx - width/2, center.dy + height/10),
      Offset(center.dx + width/2, center.dy + height/10),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx + width/3, center.dy - height/6),
      Offset(center.dx + width/3, center.dy + height/2 + height*0.14),
      guidePaint
    );
  }

  static void _drawGuide5(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final width = 120.0;
    final height = 180.0;
    final circleRadius = 40.0 * 2.4;

    canvas.drawLine(
      Offset(center.dx - width/2, center.dy - height/2),
      Offset(center.dx + width/2, center.dy - height/2),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - width/2, center.dy - height/2),
      Offset(center.dx - width/2, center.dy),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - width/2, center.dy),
      Offset(center.dx + 20, center.dy),
      guidePaint
    );

    final circleCenter = Offset(center.dx, center.dy + height/4 + 50);

    double startAngleGap = 3*pi/2 - pi/6 - (57 * pi / 180);
    double endAngleGap = 3*pi/2 + pi/6 - (57 * pi / 180);

    startAngleGap = startAngleGap % (2 * pi);
    if (startAngleGap < 0) startAngleGap += 2 * pi;

    endAngleGap = endAngleGap % (2 * pi);
    if (endAngleGap < 0) endAngleGap += 2 * pi;

    final circlePath = Path();
    if (startAngleGap > endAngleGap) {
      circlePath.addArc(
        Rect.fromCircle(center: circleCenter, radius: circleRadius),
        endAngleGap,
        startAngleGap - endAngleGap + 2 * pi
      );
    } else {
      circlePath.addArc(
        Rect.fromCircle(center: circleCenter, radius: circleRadius),
        endAngleGap,
        2 * pi - (endAngleGap - startAngleGap)
      );
    }
    canvas.drawPath(circlePath, guidePaint);
  }

  static void _drawGuide6(Canvas canvas, Size size, Paint guidePaint) {
    final centerX = size.width / 2 - 15.0;
    final centerY = size.height / 2;
    final center = Offset(centerX, centerY);
    final circleRadius = 60.0;
    final verticalLength = 160.0 * 1.16;
    final curveAmplitude = 45.0;

    final path = Path();
    path.moveTo(center.dx + curveAmplitude, center.dy - verticalLength/2);
    path.quadraticBezierTo(
      center.dx - 5, center.dy - verticalLength/2 + 40,
      center.dx - circleRadius/2, center.dy
    );
    canvas.drawPath(path, guidePaint);
    canvas.drawCircle(
      Offset(center.dx, center.dy + verticalLength/4),
      circleRadius,
      guidePaint
    );
  }

  static void _drawGuide7(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final width = 140.0;
    final height = 180.0;

    canvas.drawLine(
      Offset(center.dx - width/2, center.dy - height/2),
      Offset(center.dx + width/2, center.dy - height/2),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx + width/2, center.dy - height/2),
      Offset(center.dx - width/2 + width * 0.3, center.dy + height/2),
      guidePaint
    );
  }

  static void _drawGuide8(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final topCircleRadius = 50.0;
    final bottomCircleRadius = topCircleRadius * 1.2;
    final verticalOffset = 90.0;

    canvas.drawCircle(Offset(center.dx, center.dy - 25), topCircleRadius, guidePaint);
    canvas.drawCircle(Offset(center.dx, center.dy + verticalOffset), bottomCircleRadius, guidePaint);
  }

  static void _drawGuide9(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final circleRadius = 60.0;
    final verticalLength = 160.0;

    canvas.drawCircle(
      Offset(center.dx, center.dy - verticalLength/4),
      circleRadius,
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx + circleRadius - 5, center.dy - verticalLength/4),
      Offset(center.dx + circleRadius - 5, center.dy + verticalLength * 3/4),
      guidePaint
    );
  }
}

// ============================================
// CLASE PRINCIPAL UNIFICADA
// ============================================
class NumberActivity extends StatelessWidget {
  final int number;

  const NumberActivity({Key? key, required this.number}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = NumberConfig.configs[number];
    if (config == null) {
      return Scaffold(
        body: Center(
          child: Text('Número $number no configurado'),
        ),
      );
    }

    return ActivityWrapper(
      activityName: 'n_$number',
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Comic Sans MS',
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: config.gradientColors,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      "$number",
                      style: TextStyle(
                        fontSize: 250,
                        color: Colors.white.withOpacity(0.3),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Center(
                    child: NumberPoints(config: config),
                  ),
                  _buildHomeButton(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeButton(BuildContext context) {
    return Positioned(
      top: 20,
      left: 20,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed('level_selection'),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.yellow,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Icon(Icons.home, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}

class NumberPoints extends StatefulWidget {
  final NumberConfig config;

  const NumberPoints({Key? key, required this.config}) : super(key: key);

  @override
  NumberPointsState createState() => NumberPointsState();
}

class NumberPointsState extends State<NumberPoints> with TickerProviderStateMixin {
  late List<bool> touched;
  late List<bool> visiblePoints;
  late ConfettiController _confettiController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  bool _activityCompleted = false;

  final List<Color> pointColors = [
    Colors.red, Colors.blue, Colors.green, Colors.yellow,
    Colors.orange, Colors.purple, Colors.pink,
  ];

  @override
  void initState() {
    super.initState();
    touched = List.generate(widget.config.totalPoints, (index) => false);
    visiblePoints = List.generate(widget.config.totalPoints, (index) => true);

    _confettiController = ConfettiController(duration: Duration(seconds: 3));
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)
    );

    _preloadAudio();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _pulseController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _preloadAudio() async {
    try {
      await _audioPlayer.setSource(AssetSource('sounds/burbujas.mp3'));
      await _audioPlayer.setVolume(1.0);
    } catch (e) {
      print('Error al precargar audio: $e');
    }
  }

  void _playBubbleSound() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/burbujas.mp3'));
    } catch (e) {
      print('Error al reproducir sonido: $e');
    }
  }

  void _checkAllGreen() {
    bool allTouched = touched.every((t) => t);

    if (allTouched && !_activityCompleted) {
      setState(() => _activityCompleted = true);
      _confettiController.play();
      LevelManager.completeActivity('n_${widget.config.number}');
      Future.delayed(Duration(seconds: 4), _showCompletionDialog);
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🎉 ¡Genial! 🎉',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue[700]),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.amber, size: 80),
            SizedBox(height: 15),
            Text(
              '¡Has completado el número ${widget.config.number} perfectamente!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final nextActivity = await LevelManager.getNextActivity(widget.config.number);
              if (nextActivity != null) {
                Navigator.of(context).pushReplacementNamed(nextActivity);
              } else {
                Navigator.of(context).pushReplacementNamed('level_selection');
              }
            },
            child: Text('Siguiente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacementNamed('level_selection');
            },
            child: Text('Volver al Menú', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _handleTouch(Offset position) {
    List<Offset> points = widget.config.calculatePoints(widget.config.totalPoints);

    for (int i = 0; i < points.length; i++) {
      if ((position - points[i]).distance < 30 && !touched[i]) {
        setState(() {
          touched[i] = true;
          _checkAllGreen();
        });
        _playBubbleSound();
        HapticFeedback.lightImpact();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: GestureDetector(
                child: CustomPaint(
                  size: Size(300, 300),
                  painter: NumberPainter(
                    touched: touched,
                    colors: pointColors,
                    visiblePoints: visiblePoints,
                    config: widget.config,
                  ),
                ),
                onPanStart: (details) {
                  final RenderBox renderBox = context.findRenderObject() as RenderBox;
                  _handleTouch(renderBox.globalToLocal(details.globalPosition));
                },
                onPanUpdate: (details) {
                  final RenderBox renderBox = context.findRenderObject() as RenderBox;
                  _handleTouch(renderBox.globalToLocal(details.globalPosition));
                },
                onTapDown: (details) {
                  final RenderBox renderBox = context.findRenderObject() as RenderBox;
                  _handleTouch(renderBox.globalToLocal(details.globalPosition));
                },
              ),
            );
          }
        ),
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          numberOfParticles: 150,
          emissionFrequency: 0.3,
          colors: pointColors,
          gravity: 0.1,
          maxBlastForce: 30,
          minBlastForce: 15,
          particleDrag: 0.05,
        ),
      ],
    );
  }
}

class NumberPainter extends CustomPainter {
  final List<bool> touched;
  final List<Color> colors;
  final List<bool> visiblePoints;
  final NumberConfig config;

  NumberPainter({
    required this.touched,
    required this.colors,
    required this.visiblePoints,
    required this.config,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint guidePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    config.drawGuide(canvas, size, guidePaint);

    List<Offset> points = config.calculatePoints(touched.length);

    for (int i = 0; i < points.length; i++) {
      if (i < visiblePoints.length && visiblePoints[i]) {
        final shadowPaint = Paint()
          ..color = Colors.black26
          ..style = PaintingStyle.fill
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawCircle(
          Offset(points[i].dx + 2, points[i].dy + 2),
          touched[i] ? 18 : 14,
          shadowPaint
        );

        canvas.drawCircle(
          points[i],
          touched[i] ? 17 : 13,
          Paint()..color = touched[i]
            ? colors[i % colors.length]
            : Colors.grey[350]!
        );

        if (touched[i]) {
          canvas.drawCircle(
            Offset(points[i].dx - 4, points[i].dy - 4),
            6,
            Paint()..color = Colors.white.withOpacity(0.6)
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}