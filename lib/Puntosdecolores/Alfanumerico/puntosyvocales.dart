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
        'vocales_level_selection': (context) => VocalesLevelSelectionScreen(),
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
// PANTALLA DE SELECCIÓN DE NIVELES - DISEÑO HORIZONTAL
// ============================================
class VocalesLevelSelectionScreen extends StatefulWidget {
  @override
  _VocalesLevelSelectionScreenState createState() => _VocalesLevelSelectionScreenState();
}

class _VocalesLevelSelectionScreenState extends State<VocalesLevelSelectionScreen> with TickerProviderStateMixin {
  Set<String> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  final List<String> vowels = ['A', 'E', 'I', 'O', 'U'];
  final int totalLevels = 5;
  late AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _loadProgress();
    _bounceController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      completedLevels = (prefs.getStringList('completed_vowels') ?? []).toSet();

      if (completedLevels.isEmpty) {
        currentLevel = 0;
      } else {
        for (int i = 0; i < totalLevels; i++) {
          if (!completedLevels.contains('vocal_${vowels[i].toLowerCase()}')) {
            currentLevel = i;
            break;
          }
        }
        if (completedLevels.length == totalLevels) {
          currentLevel = totalLevels - 1;
        }
      }

      isLoading = false;
    });
  }

  void handleLevelClick(int levelId) {
    if (levelId <= currentLevel) {
      HapticFeedback.mediumImpact();
      Navigator.pushNamed(context, 'vocal_${vowels[levelId].toLowerCase()}').then((_) {
        _loadProgress();
      });
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.lock, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text('¡Completa la vocal ${vowels[levelId - 1]} primero!'),
              ),
            ],
          ),
          duration: Duration(seconds: 2),
          backgroundColor: Color(0xFFFF4B4B),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFF58CC02),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 3,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFF58CC02),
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
    int totalCompleted = completedLevels.length;
    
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
                  'Vocales',
                  style: TextStyle(
                    fontSize: 26,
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.emoji_events, color: Color(0xFFFFC800), size: 20),
                      SizedBox(width: 8),
                      Text(
                        '$totalCompleted/$totalLevels',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 48),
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
        children: List.generate(totalLevels * 2 - 1, (index) {
          if (index.isOdd) {
            // Conector entre niveles
            final levelIndex = index ~/ 2;
            return _buildConnector(levelIndex);
          } else {
            // Nivel
            final levelIndex = index ~/ 2;
            return _buildLevelButton(levelIndex);
          }
        }),
      ),
    );
  }

  Widget _buildConnector(int levelIndex) {
    final isCompleted = completedLevels.contains('vocal_${vowels[levelIndex].toLowerCase()}');
    
    return Container(
      width: 80,
      height: 6,
      margin: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isCompleted ? Color(0xFFFFC800) : Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildLevelButton(int levelId) {
    final isActive = levelId == currentLevel;
    final isCompleted = completedLevels.contains('vocal_${vowels[levelId].toLowerCase()}');
    final isLocked = levelId > currentLevel;

    // Alternar posición vertical
    double verticalOffset = 0;
    if (levelId % 2 == 1) {
      verticalOffset = 60;
    }

    return Transform.translate(
      offset: Offset(0, verticalOffset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => handleLevelClick(levelId),
            child: AnimatedBuilder(
              animation: _bounceController,
              builder: (context, child) {
                double bounceValue = isActive
                    ? sin(_bounceController.value * 2 * pi) * 10
                    : 0;
                
                return Transform.translate(
                  offset: Offset(0, bounceValue),
                  child: _buildLevelCircle(levelId, isActive, isCompleted, isLocked),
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
              'Vocal ${vowels[levelId]}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isLocked ? Colors.grey[600] : _getLevelColor(levelId),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCircle(int levelId, bool isActive, bool isCompleted, bool isLocked) {
    Color levelColor = _getLevelColor(levelId);
    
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
              color: _getButtonColor(levelColor, isLocked, isCompleted, isActive),
              shape: BoxShape.circle,
              border: Border.all(
                color: _getBorderColor(levelColor, isLocked, isCompleted, isActive),
                width: 7,
              ),
              boxShadow: [
                BoxShadow(
                  color: _getShadowColor(levelColor, isLocked, isCompleted, isActive),
                  offset: Offset(0, 7),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: isLocked
                  ? Icon(
                      Icons.lock_rounded,
                      size: 50,
                      color: Colors.white,
                    )
                  : Text(
                      vowels[levelId],
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: isCompleted 
                            ? Colors.white 
                            : (isActive ? levelColor : Colors.white),
                      ),
                    ),
            ),
          ),
          // Estrella de completado
          if (isCompleted && !isLocked)
            Positioned(
              top: -5,
              right: -5,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(0xFFFFC800),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          // Badge de subtítulo
          if (!isLocked)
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
                    _getVowelSubtitle(levelId),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: levelColor,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getLevelColor(int levelId) {
    switch (levelId) {
      case 0: return Color(0xFF58CC02); // A - Verde
      case 1: return Color(0xFF1CB0F6); // E - Azul
      case 2: return Color(0xFFFF9600); // I - Naranja
      case 3: return Color(0xFFFF4B4B); // O - Rojo
      case 4: return Color(0xFF9C27B0); // U - Morado
      default: return Color(0xFF58CC02);
    }
  }

  String _getVowelSubtitle(int levelId) {
    switch (levelId) {
      case 0: return 'A';
      case 1: return 'E';
      case 2: return 'I';
      case 3: return 'O';
      case 4: return 'U';
      default: return '';
    }
  }

  Color _getButtonColor(Color baseColor, bool isLocked, bool isCompleted, bool isActive) {
    if (isLocked) return Color(0xFFBDBDBD);
    if (isCompleted) return Color(0xFFFFC800);
    if (isActive) return Colors.white;
    return baseColor;
  }

  Color _getBorderColor(Color baseColor, bool isLocked, bool isCompleted, bool isActive) {
    if (isLocked) return Color(0xFF9E9E9E);
    if (isCompleted) return Color(0xFFE6A800);
    if (isActive) return Color(0xFFE5E5E5);
    return _darkenColor(baseColor, 0.2);
  }

  Color _getShadowColor(Color baseColor, bool isLocked, bool isCompleted, bool isActive) {
    if (isLocked) return Color(0xFF757575);
    if (isCompleted) return Color(0xFFCC9A00);
    if (isActive) return Color(0xFFCCCCCC);
    return _darkenColor(baseColor, 0.3);
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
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
      totalPoints: 42,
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

  static List<Offset> _calculateAPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 130.0;
    final angle = 2 * pi / 33;

    for (int i = 0; i < 33; i++) {
      final x = center.dx + radius * cos(angle * i);
      final y = center.dy + radius * sin(angle * i);
      points.add(Offset(x, y));
    }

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
    
    final spacing = 20.0;
    for (int i = 1; i <= 5; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy));
    }
    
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

    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(startX + horizontalLength / 2, startY + t * verticalLength));
    }

    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(startX + t * horizontalLength, startY));
    }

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

    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(startX, startY + t * verticalLength));
    }
    
    for (int i = 0; i < horizontalPoints; i++) {
      double t = i / (horizontalPoints - 1);
      points.add(Offset(startX + t * horizontalLength, startY + verticalLength));
    }
    
    for (int i = 0; i < verticalPoints; i++) {
      double t = i / (verticalPoints - 1);
      points.add(Offset(startX + horizontalLength, startY + t * verticalLength));
    }

    return points;
  }

  static void _drawGuideA(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 130.0;
    
    canvas.drawCircle(center, radius, guidePaint);
    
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
    
    canvas.drawLine(
      Offset(center.dx + 20, center.dy),
      Offset(center.dx + 120, center.dy),
      guidePaint
    );
    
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
    
    canvas.drawLine(
      Offset(startX, startY),
      Offset(startX + horizontalLength, startY),
      guidePaint,
    );
    
    canvas.drawLine(
      Offset(startX, startY + verticalLength),
      Offset(startX + horizontalLength, startY + verticalLength),
      guidePaint,
    );
    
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

    canvas.drawLine(
      Offset(startX, startY),
      Offset(startX, startY + verticalLength),
      guidePaint
    );
    
    canvas.drawLine(
      Offset(startX, startY + verticalLength),
      Offset(startX + horizontalLength, startY + verticalLength),
      guidePaint
    );
    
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
        onTap: () => Navigator.of(context).pop(),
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
          child: Icon(Icons.home, color: Colors.white, size: 30),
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
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green[700]),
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
                Navigator.of(context).pop();
              }
            },
            child: Text('Siguiente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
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