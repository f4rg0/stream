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

class VowelLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende Vocales',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: 'level_selection',
      routes: {
        'level_selection': (context) => LevelSelectionScreen(),
        'vocal_a': (context) => VowelActivity(vowel: 'A'),
        'vocal_e': (context) => VowelActivity(vowel: 'E'),
        'vocal_i': (context) => VowelActivity(vowel: 'I'),
        'vocal_o': (context) => VowelActivity(vowel: 'O'),
        'vocal_u': (context) => VowelActivity(vowel: 'U'),
      },
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN DE NIVELES
// ============================================
class LevelSelectionScreen extends StatefulWidget {
  @override
  _LevelSelectionScreenState createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  Set<String> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  final List<String> vowels = ['A', 'E', 'I', 'O', 'U'];
  final int totalLevels = 5;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      completedLevels = (prefs.getStringList('completed_vowels') ?? []).toSet();

      // Calcular el nivel actual basado en los completados
      if (completedLevels.isEmpty) {
        currentLevel = 0;
      } else {
        // Encontrar el primer nivel no completado
        for (int i = 0; i < totalLevels; i++) {
          if (!completedLevels.contains('vocal_${vowels[i].toLowerCase()}')) {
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

  BoxDecoration getLevelDecoration(int levelId) {
    final isActive = levelId == currentLevel;
    final isCompleted = completedLevels.contains('vocal_${vowels[levelId].toLowerCase()}');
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
      Navigator.of(context).pushNamed('vocal_${vowels[levelId].toLowerCase()}').then((_) {
        _loadProgress();
      });
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Completa la vocal ${vowels[levelId - 1]} primero!'),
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
        child: SingleChildScrollView(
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
                      '🎨 Aprende Vocales 🎨',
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
                          'Vocal Actual: ${vowels[currentLevel]}',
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

              // Vowel Grid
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
                child: Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: List.generate(totalLevels, (index) {
                    final levelId = index;
                    final isLocked = levelId > currentLevel;
                    final isCompleted = completedLevels.contains('vocal_${vowels[levelId].toLowerCase()}');

                    return GestureDetector(
                      onTap: () => handleLevelClick(levelId),
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: getLevelDecoration(levelId),
                        child: Stack(
                          children: [
                            Center(
                              child: isLocked
                                  ? const Icon(
                                      Icons.lock,
                                      size: 40,
                                      color: Color(0xFF9CA3AF),
                                    )
                                  : Text(
                                      vowels[levelId],
                                      style: const TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                            if (isCompleted && !isLocked)
                              Positioned(
                                top: 5,
                                right: 5,
                                child: Icon(
                                  Icons.star,
                                  color: Color(0xFFFCD34D),
                                  size: 24,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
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
                      '🎮 Haz clic en una vocal para aprenderla',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Completa vocales para desbloquear las siguientes',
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
      ),
    );
  }
}

// ============================================
// LEVEL MANAGER CON PERSISTENCIA
// ============================================
class LevelManager {
  static Future<void> completeActivity(String activityName) async {
    print('✅ Actividad completada: $activityName');
    final prefs = await SharedPreferences.getInstance();

    List<String> completed = prefs.getStringList('completed_vowels') ?? [];
    if (!completed.contains(activityName)) {
      completed.add(activityName);
      await prefs.setStringList('completed_vowels', completed);
    }
  }

  static Future<String?> getNextActivity(String currentVowel) async {
    final vowels = ['a', 'e', 'i', 'o', 'u'];
    final currentIndex = vowels.indexOf(currentVowel.toLowerCase());
    
    if (currentIndex < vowels.length - 1) {
      return 'vocal_${vowels[currentIndex + 1]}';
    }
    return null;
  }
}

// ============================================
// SIMULACIÓN DE ACTIVITY WRAPPER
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
// CONFIGURACIÓN DE VOCALES
// ============================================
class VowelConfig {
  final String vowel;
  final int totalPoints;
  final List<Color> gradientColors;
  final List<Offset> Function(Size size) calculatePoints;
  final void Function(Canvas canvas, Size size, Paint guidePaint) drawGuide;

  VowelConfig({
    required this.vowel,
    required this.totalPoints,
    required this.gradientColors,
    required this.calculatePoints,
    required this.drawGuide,
  });

  static final Map<String, VowelConfig> configs = {
    'A': VowelConfig(
      vowel: 'A',
      totalPoints: 42, // 33 círculo + 9 línea
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculateAPoints,
      drawGuide: _drawGuideA,
    ),
    'E': VowelConfig(
      vowel: 'E',
      totalPoints: 28,
      gradientColors: [Colors.green[200]!, Colors.teal[100]!],
      calculatePoints: _calculateEPoints,
      drawGuide: _drawGuideE,
    ),
    'I': VowelConfig(
      vowel: 'I',
      totalPoints: 30,
      gradientColors: [Colors.orange[200]!, Colors.yellow[100]!],
      calculatePoints: _calculateIPoints,
      drawGuide: _drawGuideI,
    ),
    'O': VowelConfig(
      vowel: 'O',
      totalPoints: 33,
      gradientColors: [Colors.pink[200]!, Colors.red[100]!],
      calculatePoints: _calculateOPoints,
      drawGuide: _drawGuideO,
    ),
    'U': VowelConfig(
      vowel: 'U',
      totalPoints: 30,
      gradientColors: [Colors.indigo[200]!, Colors.cyan[100]!],
      calculatePoints: _calculateUPoints,
      drawGuide: _drawGuideU,
    ),
  };

  // ============================================
  // FUNCIONES DE CÁLCULO DE PUNTOS
  // ============================================

  static List<Offset> _calculateAPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 130.0;
    final angle = 2 * pi / 33;

    // Círculo (33 puntos)
    for (int i = 0; i < 33; i++) {
      final x = center.dx + radius * cos(angle * i);
      final y = center.dy + radius * sin(angle * i);
      points.add(Offset(x, y));
    }

    // Línea vertical derecha (9 puntos)
    final lineX = center.dx + radius + 10;
    final lineTop = center.dy - radius;
    final lineBottom = center.dy + radius;
    final distanceBetweenPoints = (lineBottom - lineTop) / 8;

    for (int i = 0; i < 9; i++) {
      points.add(Offset(lineX, lineTop + i * distanceBetweenPoints));
    }

    return points;
  }

  static List<Offset> _calculateEPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;
    
    // Línea horizontal media (5 puntos)
    final spacing = 20.0;
    for (int i = 1; i <= 5; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy));
    }
    
    // Arco semicircular (23 puntos)
    final double rotationAngle = 60 * pi / 100;
    for (int i = -45; i <= 230; i += 12) {
      final angle = i * pi / 170;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      final rotatedX = center.dx + (x - center.dx) * cos(rotationAngle) - (y - center.dy) * sin(rotationAngle);
      final rotatedY = center.dy + (x - center.dx) * sin(rotationAngle) + (y - center.dy) * cos(rotationAngle);
      points.add(Offset(rotatedX, rotatedY));
    }
    
    return points;
  }

  static List<Offset> _calculateIPoints(Size size) {
    List<Offset> points = [];
    final verticalLength = 250.0;
    final horizontalLength = 80.0;
    final startX = size.width / 2 - (horizontalLength / 2);
    final startY = size.height / 2 - (verticalLength / 2);
    
    int horizontalPoints = 5;
    int verticalPoints = 20;

    // Línea vertical central
    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(startX + horizontalLength / 2, startY + t * verticalLength));
    }

    // Línea horizontal superior
    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(startX + t * horizontalLength, startY));
    }

    // Línea horizontal inferior
    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(startX + t * horizontalLength, startY + verticalLength));
    }

    return points;
  }

  static List<Offset> _calculateOPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 110.0;
    final angle = 2 * pi / 33;

    for (int i = 0; i < 33; i++) {
      final x = center.dx + radius * cos(angle * i);
      final y = center.dy + radius * sin(angle * i);
      points.add(Offset(x, y));
    }

    return points;
  }

  static List<Offset> _calculateUPoints(Size size) {
    List<Offset> points = [];
    final verticalLength = 250.0;
    final horizontalLength = 150.0;
    final startX = size.width / 2 - horizontalLength / 2;
    final startY = size.height / 2 - verticalLength / 2;
    
    int verticalPoints = 10;
    int horizontalPoints = 10;

    // Línea vertical izquierda
    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(startX, startY + t * verticalLength));
    }
    
    // Línea horizontal inferior
    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(startX + t * horizontalLength, startY + verticalLength));
    }
    
    // Línea vertical derecha
    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(startX + horizontalLength, startY + t * verticalLength));
    }

    return points;
  }

  // ============================================
  // FUNCIONES DE DIBUJO DE GUÍAS
  // ============================================

  static void _drawGuideA(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 130.0;
    
    // Círculo
    canvas.drawCircle(center, radius, guidePaint);
    
    // Línea vertical
    final lineX = center.dx + radius + 10;
    canvas.drawLine(
      Offset(lineX, center.dy - radius),
      Offset(lineX, center.dy + radius),
      guidePaint
    );
  }

  static void _drawGuideE(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;
    
    // Línea horizontal
    canvas.drawLine(
      Offset(center.dx + 20, center.dy),
      Offset(center.dx + 120, center.dy),
      guidePaint
    );
    
    // Arco semicircular
    final path = Path();
    final double rotationAngle = 60 * pi / 100;
    
    for (int i = -45; i <= 230; i += 5) {
      final angle = i * pi / 170;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      final rotatedX = center.dx + (x - center.dx) * cos(rotationAngle) - (y - center.dy) * sin(rotationAngle);
      final rotatedY = center.dy + (x - center.dx) * sin(rotationAngle) + (y - center.dy) * cos(rotationAngle);
      
      if (i == -45) {
        path.moveTo(rotatedX, rotatedY);
      } else {
        path.lineTo(rotatedX, rotatedY);
      }
    }
    canvas.drawPath(path, guidePaint);
  }

  static void _drawGuideI(Canvas canvas, Size size, Paint guidePaint) {
    final verticalLength = 250.0;
    final horizontalLength = 80.0;
    final startX = size.width / 2 - (horizontalLength / 2);
    final startY = size.height / 2 - (verticalLength / 2);
    
    // Línea horizontal superior
    canvas.drawLine(
      Offset(startX, startY),
      Offset(startX + horizontalLength, startY),
      guidePaint,
    );
    
    // Línea horizontal inferior
    canvas.drawLine(
      Offset(startX, startY + verticalLength),
      Offset(startX + horizontalLength, startY + verticalLength),
      guidePaint,
    );
    
    // Línea vertical central
    canvas.drawLine(
      Offset(startX + horizontalLength / 2, startY),
      Offset(startX + horizontalLength / 2, startY + verticalLength),
      guidePaint,
    );
  }

  static void _drawGuideO(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 110.0;
    canvas.drawCircle(center, radius, guidePaint);
  }

  static void _drawGuideU(Canvas canvas, Size size, Paint guidePaint) {
    final verticalLength = 250.0;
    final horizontalLength = 150.0;
    final startX = size.width / 2 - horizontalLength / 2;
    final startY = size.height / 2 - verticalLength / 2;

    // Línea vertical izquierda
    canvas.drawLine(
      Offset(startX, startY),
      Offset(startX, startY + verticalLength),
      guidePaint
    );
    
    // Línea horizontal inferior
    canvas.drawLine(
      Offset(startX, startY + verticalLength),
      Offset(startX + horizontalLength, startY + verticalLength),
      guidePaint
    );
    
    // Línea vertical derecha
    canvas.drawLine(
      Offset(startX + horizontalLength, startY),
      Offset(startX + horizontalLength, startY + verticalLength),
      guidePaint
    );
  }
}

// ============================================
// CLASE PRINCIPAL UNIFICADA
// ============================================
class VowelActivity extends StatelessWidget {
  final String vowel;

  const VowelActivity({Key? key, required this.vowel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = VowelConfig.configs[vowel];
    if (config == null) {
      return Scaffold(
        body: Center(
          child: Text('Vocal $vowel no configurada'),
        ),
      );
    }

    return ActivityWrapper(
      activityName: 'vocal_${vowel.toLowerCase()}',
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
                      vowel,
                      style: TextStyle(
                        fontSize: 250,
                        color: Colors.white.withOpacity(0.3),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Center(
                    child: VowelPoints(config: config),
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

class VowelPoints extends StatefulWidget {
  final VowelConfig config;

  const VowelPoints({Key? key, required this.config}) : super(key: key);

  @override
  VowelPointsState createState() => VowelPointsState();
}

class VowelPointsState extends State<VowelPoints> with TickerProviderStateMixin {
  late List<bool> touched;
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
      LevelManager.completeActivity('vocal_${widget.config.vowel.toLowerCase()}');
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
              '¡Has completado la vocal ${widget.config.vowel} perfectamente!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final nextActivity = await LevelManager.getNextActivity(widget.config.vowel);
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
    List<Offset> points = widget.config.calculatePoints(Size(300, 300));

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
                  painter: VowelPainter(
                    touched: touched,
                    colors: pointColors,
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

class VowelPainter extends CustomPainter {
  final List<bool> touched;
  final List<Color> colors;
  final VowelConfig config;

  VowelPainter({
    required this.touched,
    required this.colors,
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

    List<Offset> points = config.calculatePoints(size);

    for (int i = 0; i < points.length; i++) {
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

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}