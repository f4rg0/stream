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
  runApp(AlphabetLearningApp());
}

class AlphabetLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende el Abecedario',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: LevelSelectionScreen(),
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN DE NIVELES - DISEÑO HORIZONTAL DÚOLINGO
// ============================================
class LevelSelectionScreen extends StatefulWidget {
  @override
  _LevelSelectionScreenState createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> with TickerProviderStateMixin {
  Set<String> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  final List<String> letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'];
  final int totalLevels = 26;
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
      completedLevels = (prefs.getStringList('completed_letters') ?? []).toSet();

      if (completedLevels.isEmpty) {
        currentLevel = 0;
      } else {
        for (int i = 0; i < totalLevels; i++) {
          if (!completedLevels.contains(letters[i])) {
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
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LetterActivity(letter: letters[levelId]),
        ),
      ).then((_) {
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
                child: Text('¡Completa la letra ${letters[levelId - 1]} primero!'),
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
          Expanded(
            child: Column(
              children: [
                Text(
                  'Abecedario',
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
            final levelIndex = index ~/ 2;
            return _buildConnector(levelIndex);
          } else {
            final levelIndex = index ~/ 2;
            return _buildLevelButton(levelIndex);
          }
        }),
      ),
    );
  }

  Widget _buildConnector(int levelIndex) {
    final isCompleted = completedLevels.contains(letters[levelIndex]);
    
    return Container(
      width: 60,
      height: 6,
      margin: EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isCompleted ? Color(0xFFFFC800) : Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildLevelButton(int levelId) {
    final isActive = levelId == currentLevel;
    final isCompleted = completedLevels.contains(letters[levelId]);
    final isLocked = levelId > currentLevel;

    double verticalOffset = 0;
    if (levelId % 3 == 1) {
      verticalOffset = 60;
    } else if (levelId % 3 == 2) {
      verticalOffset = -60;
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
              'Letra ${letters[levelId]}',
              style: TextStyle(
                fontSize: 14,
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
      width: 90,
      height: 90,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: -6,
            left: 0,
            right: 0,
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(45),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: _getButtonColor(levelColor, isLocked, isCompleted, isActive),
              shape: BoxShape.circle,
              border: Border.all(
                color: _getBorderColor(levelColor, isLocked, isCompleted, isActive),
                width: 6,
              ),
              boxShadow: [
                BoxShadow(
                  color: _getShadowColor(levelColor, isLocked, isCompleted, isActive),
                  offset: Offset(0, 5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: isLocked
                  ? Icon(
                      Icons.lock_rounded,
                      size: 35,
                      color: Colors.white,
                    )
                  : Text(
                      letters[levelId],
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: isCompleted 
                            ? Colors.white 
                            : (isActive ? levelColor : Colors.white),
                      ),
                    ),
            ),
          ),
          if (isCompleted && !isLocked)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Color(0xFFFFC800),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getLevelColor(int levelId) {
    List<Color> colors = [
      Color(0xFF58CC02),
      Color(0xFF1CB0F6),
      Color(0xFFFF9600),
      Color(0xFFFF4B4B),
      Color(0xFF9C27B0),
      Color(0xFF00BCD4),
    ];
    return colors[levelId % colors.length];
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
  static final List<String> letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'];

  static Future<void> completeActivity(String activityName) async {
    print('✅ Actividad completada: $activityName');
    final prefs = await SharedPreferences.getInstance();
    final letter = activityName.replaceAll('l_', '');

    List<String> completed = prefs.getStringList('completed_letters') ?? [];
    if (!completed.contains(letter)) {
      completed.add(letter);
      await prefs.setStringList('completed_letters', completed);
    }
  }

  static Future<String?> getNextActivity(String currentLetter) async {
    final currentIndex = letters.indexOf(currentLetter);
    if (currentIndex < letters.length - 1) {
      return letters[currentIndex + 1];
    }
    return null;
  }
}

// ============================================
// CONFIGURACIÓN DE LETRAS
// ============================================
class LetterConfig {
  final String letter;
  final int totalPoints;
  final List<Color> gradientColors;
  final List<Offset> Function(Size size) calculatePoints;
  final void Function(Canvas canvas, Size size, Paint guidePaint) drawGuide;

  LetterConfig({
    required this.letter,
    required this.totalPoints,
    required this.gradientColors,
    required this.calculatePoints,
    required this.drawGuide,
  });

  static final Map<String, LetterConfig> configs = {
    'A': LetterConfig(
      letter: 'A',
      totalPoints: 42,
      gradientColors: [Colors.indigo[200]!, Colors.cyan[100]!],
      calculatePoints: _calculateAPoints,
      drawGuide: _drawGuideA,
    ),
    'B': LetterConfig(
      letter: 'B',
      totalPoints: 43,
      gradientColors: [Colors.green[200]!, Colors.teal[100]!],
      calculatePoints: _calculateBPoints,
      drawGuide: _drawGuideB,
    ),
    'C': LetterConfig(
      letter: 'C',
      totalPoints: 14,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculateCPoints,
      drawGuide: _drawGuideC,
    ),
    'D': LetterConfig(
      letter: 'D',
      totalPoints: 43,
      gradientColors: [Colors.green[200]!, Colors.blue[100]!],
      calculatePoints: _calculateDPoints,
      drawGuide: _drawGuideD,
    ),
    'E': LetterConfig(
      letter: 'E',
      totalPoints: 29,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculateEPoints,
      drawGuide: _drawGuideE,
    ),
    'F': LetterConfig(
      letter: 'F',
      totalPoints: 29,
      gradientColors: [Colors.orange[200]!, Colors.red[100]!],
      calculatePoints: _calculateFPoints,
      drawGuide: _drawGuideF,
    ),
    'G': LetterConfig(
      letter: 'G',
      totalPoints: 29,
      gradientColors: [Colors.teal[200]!, Colors.cyan[100]!],
      calculatePoints: _calculateGPoints,
      drawGuide: _drawGuideG,
    ),
    'H': LetterConfig(
      letter: 'H',
      totalPoints: 29,
      gradientColors: [Colors.indigo[200]!, Colors.blue[100]!],
      calculatePoints: _calculateHPoints,
      drawGuide: _drawGuideH,
    ),
    'I': LetterConfig(
      letter: 'I',
      totalPoints: 29,
      gradientColors: [Colors.pink[200]!, Colors.purple[100]!],
      calculatePoints: _calculateIPoints,
      drawGuide: _drawGuideI,
    ),
    'J': LetterConfig(
      letter: 'J',
      totalPoints: 29,
      gradientColors: [Colors.yellow[200]!, Colors.orange[100]!],
      calculatePoints: _calculateJPoints,
      drawGuide: _drawGuideJ,
    ),
    'K': LetterConfig(
      letter: 'K',
      totalPoints: 29,
      gradientColors: [Colors.purple[200]!, Colors.indigo[100]!],
      calculatePoints: _calculateKPoints,
      drawGuide: _drawGuideK,
    ),
    'L': LetterConfig(
      letter: 'L',
      totalPoints: 29,
      gradientColors: [Colors.green[200]!, Colors.lime[100]!],
      calculatePoints: _calculateLPoints,
      drawGuide: _drawGuideL,
    ),
    'M': LetterConfig(
      letter: 'M',
      totalPoints: 29,
      gradientColors: [Colors.red[200]!, Colors.pink[100]!],
      calculatePoints: _calculateMPoints,
      drawGuide: _drawGuideM,
    ),
    'N': LetterConfig(
      letter: 'N',
      totalPoints: 29,
      gradientColors: [Colors.blue[200]!, Colors.teal[100]!],
      calculatePoints: _calculateNPoints,
      drawGuide: _drawGuideN,
    ),
    'O': LetterConfig(
      letter: 'O',
      totalPoints: 24,
      gradientColors: [Colors.amber[200]!, Colors.deepOrange[100]!],
      calculatePoints: _calculateOPoints,
      drawGuide: _drawGuideO,
    ),
    'P': LetterConfig(
      letter: 'P',
      totalPoints: 28,
      gradientColors: [Colors.cyan[200]!, Colors.lightBlue[100]!],
      calculatePoints: _calculatePPoints,
      drawGuide: _drawGuideP,
    ),
    'Q': LetterConfig(
      letter: 'Q',
      totalPoints: 29,
      gradientColors: [Colors.purple[200]!, Colors.pink[100]!],
      calculatePoints: _calculateQPoints,
      drawGuide: _drawGuideQ,
    ),
    'R': LetterConfig(
      letter: 'R',
      totalPoints: 34,
      gradientColors: [Colors.teal[200]!, Colors.green[100]!],
      calculatePoints: _calculateRPoints,
      drawGuide: _drawGuideR,
    ),
    'S': LetterConfig(
      letter: 'S',
      totalPoints: 24,
      gradientColors: [Colors.lime[200]!, Colors.yellow[100]!],
      calculatePoints: _calculateSPoints,
      drawGuide: _drawGuideS,
    ),
    'T': LetterConfig(
      letter: 'T',
      totalPoints: 24,
      gradientColors: [Colors.blueGrey[200]!, Colors.grey[100]!],
      calculatePoints: _calculateTPoints,
      drawGuide: _drawGuideT,
    ),
    'U': LetterConfig(
      letter: 'U',
      totalPoints: 24,
      gradientColors: [Colors.deepPurple[200]!, Colors.indigo[100]!],
      calculatePoints: _calculateUPoints,
      drawGuide: _drawGuideU,
    ),
    'V': LetterConfig(
      letter: 'V',
      totalPoints: 24,
      gradientColors: [Colors.orange[200]!, Colors.amber[100]!],
      calculatePoints: _calculateVPoints,
      drawGuide: _drawGuideV,
    ),
    'W': LetterConfig(
      letter: 'W',
      totalPoints: 24,
      gradientColors: [Colors.green[200]!, Colors.lightGreen[100]!],
      calculatePoints: _calculateWPoints,
      drawGuide: _drawGuideW,
    ),
    'X': LetterConfig(
      letter: 'X',
      totalPoints: 24,
      gradientColors: [Colors.red[200]!, Colors.pink[100]!],
      calculatePoints: _calculateXPoints,
      drawGuide: _drawGuideX,
    ),
    'Y': LetterConfig(
      letter: 'Y',
      totalPoints: 24,
      gradientColors: [Colors.cyan[200]!, Colors.teal[100]!],
      calculatePoints: _calculateYPoints,
      drawGuide: _drawGuideY,
    ),
    'Z': LetterConfig(
      letter: 'Z',
      totalPoints: 24,
      gradientColors: [Colors.brown[200]!, Colors.orange[100]!],
      calculatePoints: _calculateZPoints,
      drawGuide: _drawGuideZ,
    ),
  };

  // ============================================
  // FUNCIONES DE CÁLCULO DE PUNTOS
  // ============================================

  static List<Offset> _calculateAPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2 + 50);
    final radius = (size.width / 2 - 20) * 0.7;
    final angle = 2 * pi / 33;

    for (int i = 0; i < 33; i++) {
      final x = center.dx + radius * cos(angle * i);
      final y = center.dy + radius * sin(angle * i);
      points.add(Offset(x, y));
    }

    final lineX = size.width - 35;
    final lineTop = center.dy - radius;
    final lineBottom = center.dy + radius;
    final distanceBetweenPoints = radius / 4;

    final linePoints = [
      Offset(lineX, lineTop),
      Offset(lineX, lineTop + distanceBetweenPoints),
      Offset(lineX, lineTop + 2 * distanceBetweenPoints),
      Offset(lineX, lineTop + 3 * distanceBetweenPoints),
      Offset(lineX, center.dy),
      Offset(lineX, lineBottom - 3 * distanceBetweenPoints),
      Offset(lineX, lineBottom - 2 * distanceBetweenPoints),
      Offset(lineX, lineBottom - distanceBetweenPoints),
      Offset(lineX, lineBottom),
    ];

    points.addAll(linePoints);
    return points;
  }

  static void _drawGuideA(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2 + 50);
    final radius = (size.width / 2 - 20) * 0.7;

    canvas.drawCircle(center, radius, guidePaint);

    final lineX = size.width - 35;
    final lineTop = center.dy - radius;
    final lineBottom = center.dy + radius;
    canvas.drawLine(Offset(lineX, lineTop), Offset(lineX, lineBottom), guidePaint);
  }

  static List<Offset> _calculateBPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2 + 50);
    final radius = (size.width / 2 - 20) * 0.7;
    final angle = 2 * pi / 33;

    for (int i = 0; i < 33; i++) {
      final x = center.dx + radius * cos(angle * i);
      final y = center.dy + radius * sin(angle * i);
      points.add(Offset(x, y));
    }

    final leftmostX = center.dx - radius - 10;
    final startY = center.dy - radius - 90;
    final spacing = (radius * 2 - 40) / 5;

    for (int i = 0; i < 10; i++) {
      final x = leftmostX;
      final y = startY + (i * spacing);
      points.add(Offset(x, y));
    }

    return points;
  }

  static void _drawGuideB(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2 + 50);
    final radius = (size.width / 2 - 20) * 0.7;

    canvas.drawCircle(center, radius, guidePaint);

    final leftmostX = center.dx - radius - 10;
    final startY = center.dy - radius - 90;
    final endY = startY + (radius * 2 - 40);
    canvas.drawLine(Offset(leftmostX, startY), Offset(leftmostX, endY), guidePaint);
  }

  static List<Offset> _calculateCPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    for (int i = 45; i <= 315; i += 20) {
      final angle = i * pi / 180;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      points.add(Offset(x, y));
    }

    return points;
  }

  static void _drawGuideC(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    final path = Path();
    bool firstPoint = true;

    for (int i = 45; i <= 315; i += 5) {
      final angle = i * pi / 180;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);

      if (firstPoint) {
        path.moveTo(x, y);
        firstPoint = false;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, guidePaint);
  }

  static List<Offset> _calculateDPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2 + 50);
    final radius = (size.width / 2 - 20) * 0.7;
    final angle = 2 * pi / 33;

    for (int i = 0; i < 33; i++) {
      final x = center.dx + radius * cos(angle * i);
      final y = center.dy + radius * sin(angle * i);
      points.add(Offset(x, y));
    }

    final rightX = center.dx - radius - -190;
    final startY = center.dy - radius - 90;
    final spacing = (radius * 2 - 40) / 5;

    for (int i = 0; i < 10; i++) {
      final x = rightX;
      final y = startY + (i * spacing);
      points.add(Offset(x, y));
    }

    return points;
  }

  static void _drawGuideD(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2 + 50);
    final radius = (size.width / 2 - 20) * 0.7;

    canvas.drawCircle(center, radius, guidePaint);

    final rightX = center.dx - radius - -190;
    final startY = center.dy - radius - 90;
    final endY = startY + (radius * 2 - 40);
    canvas.drawLine(Offset(rightX, startY), Offset(rightX, endY), guidePaint);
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

  static void _drawGuideE(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;
    final spacing = 20.0;

    canvas.drawLine(
      Offset(center.dx + spacing, center.dy),
      Offset(center.dx + (spacing * 5), center.dy),
      guidePaint
    );

    final path = Path();
    final double rotationAngle = 60 * pi / 100;
    bool firstPoint = true;

    for (int i = -45; i <= 230; i += 5) {
      final angle = i * pi / 170;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      final rotatedX = center.dx + (x - center.dx) * cos(rotationAngle) - (y - center.dy) * sin(rotationAngle);
      final rotatedY = center.dy + (x - center.dx) * sin(rotationAngle) + (y - center.dy) * cos(rotationAngle);

      if (firstPoint) {
        path.moveTo(rotatedX, rotatedY);
        firstPoint = false;
      } else {
        path.lineTo(rotatedX, rotatedY);
      }
    }

    canvas.drawPath(path, guidePaint);
  }

  static List<Offset> _calculateFPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    final spacing = 20.0;
    for (int i = 1; i <= 5; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy - 50));
    }

    for (int i = -2; i <= 7; i++) {
      points.add(Offset(center.dx, center.dy + (spacing * i)));
    }

    for (int i = 1; i <= 3; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy));
    }

    return points;
  }

  static void _drawGuideF(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;

    canvas.drawLine(
      Offset(center.dx + spacing, center.dy - 50),
      Offset(center.dx + (spacing * 5), center.dy - 50),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx, center.dy - (spacing * 2)),
      Offset(center.dx, center.dy + (spacing * 7)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx + spacing, center.dy),
      Offset(center.dx + (spacing * 3), center.dy),
      guidePaint
    );
  }

  static List<Offset> _calculateGPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    for (int i = 45; i <= 315; i += 15) {
      final angle = i * pi / 180;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      points.add(Offset(x, y));
    }

    final startY = center.dy;
    final endY = center.dy + radius;
    final lineX = center.dx + radius;
    for (double y = startY; y <= endY; y += 20) {
      points.add(Offset(lineX, y));
    }

    final startX = center.dx + radius / 2;
    final endX = center.dx + radius;
    for (double x = startX; x <= endX; x += 20) {
      points.add(Offset(x, center.dy));
    }

    return points;
  }

  static void _drawGuideG(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    final path = Path();
    bool firstPoint = true;
    for (int i = 45; i <= 315; i += 5) {
      final angle = i * pi / 180;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      if (firstPoint) {
        path.moveTo(x, y);
        firstPoint = false;
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, guidePaint);

    canvas.drawLine(
      Offset(center.dx + radius, center.dy),
      Offset(center.dx + radius, center.dy + radius),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx + radius / 2, center.dy),
      Offset(center.dx + radius, center.dy),
      guidePaint
    );
  }

  static List<Offset> _calculateHPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 3;

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx - (spacing * width), center.dy + (spacing * i)));
    }

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx + (spacing * width), center.dy + (spacing * i)));
    }

    for (int i = -width; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy));
    }

    return points;
  }

  static void _drawGuideH(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 3;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy),
      Offset(center.dx + (spacing * width), center.dy),
      guidePaint
    );
  }

  static List<Offset> _calculateIPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    for (int i = -width; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy - (spacing * height)));
    }

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx, center.dy + (spacing * i)));
    }

    for (int i = -width; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy + (spacing * height)));
    }

    return points;
  }

  static void _drawGuideI(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx, center.dy - (spacing * height)),
      Offset(center.dx, center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy + (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateJPoints(Size size) {
    final List<Offset> points = [];
    final double spacing = size.width * 0.04;
    final double lineHeight = size.height * 0.55;
    final double radius = spacing * 3;

    final double startX = size.width / 2;
    final double startY = size.height / 2 - lineHeight / 3;

    for (double y = startY; y <= startY + lineHeight + radius; y += spacing) {
      points.add(Offset(startX, y));
    }

    final double curveCenterX = startX - radius;
    final double curveCenterY = startY + lineHeight + radius;

    for (int i = 0; i <= 180; i += 5) {
      final double rad = i * pi / 180;
      final double x = curveCenterX + radius * cos(rad);
      final double y = curveCenterY + radius * sin(rad);
      points.add(Offset(x, y));
    }

    return points;
  }

  static void _drawGuideJ(Canvas canvas, Size size, Paint guidePaint) {
    final double spacing = size.width * 0.04;
    final double lineHeight = size.height * 0.55;
    final double radius = spacing * 3;

    final double startX = size.width / 2;
    final double startY = size.height / 2 - lineHeight / 3;

    canvas.drawLine(
      Offset(startX, startY),
      Offset(startX, startY + lineHeight + radius),
      guidePaint,
    );

    final Path path = Path();
    bool first = true;
    final double curveCenterX = startX - radius;
    final double curveCenterY = startY + lineHeight + radius;

    for (int i = 0; i <= 180; i += 5) {
      final double rad = i * pi / 180;
      final double x = curveCenterX + radius * cos(rad);
      final double y = curveCenterY + radius * sin(rad);
      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, guidePaint);
  }

  static List<Offset> _calculateKPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 5;

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx - (spacing * 2), center.dy + (spacing * i)));
    }

    for (int i = 0; i <= width; i++) {
      points.add(Offset(center.dx - (spacing * 2) + (spacing * i), center.dy - (spacing * i * 1.4)));
    }

    for (int i = 0; i <= width; i++) {
      points.add(Offset(center.dx - (spacing * 2) + (spacing * i), center.dy + (spacing * i * 1.4)));
    }

    return points;
  }

  static void _drawGuideK(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 5;

    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * 2), center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy),
      Offset(center.dx - (spacing * 2) + (spacing * width), center.dy - (spacing * width * 1.4)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy),
      Offset(center.dx - (spacing * 2) + (spacing * width), center.dy + (spacing * width * 1.4)),
      guidePaint
    );
  }

  static List<Offset> _calculateLPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 5;

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx - (spacing * 2), center.dy + (spacing * i)));
    }

    for (int i = -2; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy + (spacing * height)));
    }

    return points;
  }

  static void _drawGuideL(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 5;

    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * 2), center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy + (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateMPoints(Size size) {
    final List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final double spacing = 20.0;
    final int height = 7;
    final int width = 4;

    final double topY = center.dy - (spacing * height);
    final double baseY = center.dy + (spacing * height);
    final double leftX = center.dx - (spacing * width);
    final double rightX = center.dx + (spacing * width);
    final double apexX = center.dx;

    for (int i = 0; i <= 2 * height; i++) {
      points.add(Offset(leftX, topY + spacing * i));
    }

    final int diagSteps = width * 2;
    for (int i = 0; i <= diagSteps; i++) {
      final double t = i / diagSteps;
      final double x = leftX + (apexX - leftX) * t;
      final double y = topY + (baseY - topY) * t;
      points.add(Offset(x, y));
    }

    for (int i = 0; i <= diagSteps; i++) {
      final double t = i / diagSteps;
      final double x = apexX + (rightX - apexX) * t;
      final double y = baseY - (baseY - topY) * t;
      points.add(Offset(x, y));
    }

    for (int i = 0; i <= 2 * height; i++) {
      points.add(Offset(rightX, topY + spacing * i));
    }

    return points;
  }

  static void _drawGuideM(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final double spacing = 20.0;
    final int height = 7;
    final int width = 4;

    final double topY = center.dy - (spacing * height);
    final double baseY = center.dy + (spacing * height);
    final double leftX = center.dx - (spacing * width);
    final double rightX = center.dx + (spacing * width);
    final double apexX = center.dx;

    canvas.drawLine(Offset(leftX, topY), Offset(leftX, baseY), guidePaint);
    canvas.drawLine(Offset(leftX, baseY), Offset(apexX, topY), guidePaint);
    canvas.drawLine(Offset(apexX, topY), Offset(rightX, baseY), guidePaint);
    canvas.drawLine(Offset(rightX, baseY), Offset(rightX, topY), guidePaint);
  }

  static List<Offset> _calculateNPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx - (spacing * width), center.dy + (spacing * i)));
    }

    for (int i = 0; i <= (width * 2); i++) {
      points.add(Offset(center.dx - (spacing * width) + (spacing * i), center.dy - (spacing * height) + (spacing * i * 1.75)));
    }

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx + (spacing * width), center.dy + (spacing * i)));
    }

    return points;
  }

  static void _drawGuideN(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateOPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5;

    for (int i = 0; i < 360; i += 15) {
      final angle = i * pi / 180;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      points.add(Offset(x, y));
    }
    return points;
  }

  static void _drawGuideO(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5;
    canvas.drawCircle(center, radius, guidePaint);
  }

  static List<Offset> _calculatePPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final radius = 3.0 * spacing;

    final double lineX = center.dx - (spacing * 2);
    final double topY = center.dy - (spacing * height);
    final double circleCenterX = lineX + radius;
    final double circleCenterY = topY + radius;

    for (int i = 0; i <= 2 * height; i++) {
      points.add(Offset(lineX, topY + spacing * i));
    }

    final int steps = 36;
    for (int i = 0; i < steps; i++) {
      final double angle = 2 * pi * i / steps;
      final double x = circleCenterX + radius * cos(angle);
      final double y = circleCenterY + radius * sin(angle);
      points.add(Offset(x, y));
    }

    return points;
  }

  static void _drawGuideP(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final radius = 3.0 * spacing;

    final double lineX = center.dx - (spacing * 2);
    final double topY = center.dy - (spacing * height);
    final double circleCenterX = lineX + radius;
    final double circleCenterY = topY + radius;

    canvas.drawLine(
      Offset(lineX, topY),
      Offset(lineX, center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawCircle(
      Offset(circleCenterX, circleCenterY),
      radius,
      guidePaint
    );
  }

  static List<Offset> _calculateQPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5;

    for (int i = 0; i < 360; i += 15) {
      final angle = i * pi / 180;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      points.add(Offset(x, y));
    }

    for (int i = 0; i < 6; i++) {
      points.add(Offset(center.dx + 40 + (i * 20), center.dy + 40 + (i * 10)));
    }
    return points;
  }

  static void _drawGuideQ(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5;
    canvas.drawCircle(center, radius, guidePaint);
    canvas.drawLine(
      Offset(center.dx + 40, center.dy + 40),
      Offset(center.dx + 80, center.dy + 80),
      guidePaint
    );
  }

  static List<Offset> _calculateRPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;

    for (int i = -height; i <= 2; i++) {
      points.add(Offset(center.dx - (spacing * 2), center.dy + (spacing * i)));
    }

    for (int i = 0; i <= 4; i++) {
      points.add(Offset(
        center.dx - (spacing * 2) + (i * 10.4),
        center.dy - (spacing * height) + 20 - (i * 3)
      ));
    }

    for (int i = 1; i <= 3; i++) {
      points.add(Offset(
        center.dx - (spacing * 2) + 31.2 + (i * 7.8),
        center.dy - (spacing * height) + 20 - 9 + (i * 4)
      ));
    }

    return points;
  }

  static void _drawGuideR(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;

    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * 2), center.dy + (spacing * 2)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy - (spacing * height) + 20),
      Offset(center.dx - (spacing * 2) + 31.2, center.dy - (spacing * height) + 20 - 9),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx - (spacing * 2) + 31.2, center.dy - (spacing * height) + 20 - 9),
      Offset(center.dx - (spacing * 2) + 54.6, center.dy - (spacing * height) + 20 - 1),
      guidePaint
    );
  }

  static List<Offset> _calculateSPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    for (int i = -140; i <= 102; i += 14) {
      final angle = i * pi / 180;
      final x = center.dx - radius * cos(angle);
      final y = center.dy - radius + radius * sin(angle);
      points.add(Offset(x, y));
    }

    for (int i = 300; i <= 530; i += 15) {
      final angle = i * pi / 185;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius + radius * sin(angle);
      points.add(Offset(x, y));
    }

    return points;
  }

  static void _drawGuideS(Canvas canvas, Size size, Paint guidePaint) {
    final points = _calculateSPoints(size);
    
    Path sPath = Path();
    if (points.isNotEmpty) {
      sPath.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        sPath.lineTo(points[i].dx, points[i].dy);
      }
    }
    canvas.drawPath(sPath, guidePaint);
  }

  static List<Offset> _calculateTPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 5;

    for (int i = -width; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy - (spacing * height)));
    }

    for (int i = -height; i <= height; i++) {
      points.add(Offset(center.dx, center.dy + (spacing * i)));
    }
    return points;
  }

  static void _drawGuideT(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 5;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx, center.dy - (spacing * height)),
      Offset(center.dx, center.dy + (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateUPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final radius = 4 * spacing;

    for (int i = -height; i <= 3; i++) {
      points.add(Offset(center.dx - radius, center.dy + (spacing * i)));
    }

    for (int i = 0; i <= 180; i += 15) {
      final angle = i * pi / 180;
      final x = center.dx - radius * cos(angle);
      final y = center.dy + (spacing * 3) + radius * sin(angle);
      points.add(Offset(x, y));
    }

    for (int i = -height; i <= 3; i++) {
      points.add(Offset(center.dx + radius, center.dy + (spacing * i)));
    }
    return points;
  }

  static void _drawGuideU(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final radius = 4 * spacing;

    canvas.drawLine(
      Offset(center.dx - radius, center.dy - (spacing * height)),
      Offset(center.dx - radius, center.dy + (spacing * 3)),
      guidePaint
    );

    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx, center.dy + (spacing * 3)), radius: radius),
      pi,
      pi,
      false,
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx + radius, center.dy - (spacing * height)),
      Offset(center.dx + radius, center.dy + (spacing * 3)),
      guidePaint
    );
  }

  static List<Offset> _calculateVPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    for (int i = 0; i <= height; i++) {
      points.add(Offset(center.dx - (spacing * width) + (spacing * i * 0.57), center.dy - (spacing * height) + (spacing * i * 2)));
    }

    for (int i = 0; i <= height; i++) {
      points.add(Offset(center.dx + (spacing * i * 0.57), center.dy + (spacing * height) - (spacing * i * 2)));
    }
    return points;
  }

  static void _drawGuideV(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx, center.dy + (spacing * height)),
      guidePaint
    );

    canvas.drawLine(
      Offset(center.dx, center.dy + (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateWPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    for (int i = 0; i <= height; i++) {
      points.add(Offset(center.dx - (spacing * width) + (spacing * i * 0.285), center.dy - (spacing * height) + (spacing * i * 2)));
    }
    for (int i = 0; i <= height; i++) {
      points.add(Offset(center.dx - (spacing * 2) + (spacing * i * 0.285), center.dy + (spacing * height) - (spacing * i * 2)));
    }
    for (int i = 0; i <= height; i++) {
      points.add(Offset(center.dx + (spacing * i * 0.285), center.dy - (spacing * height) + (spacing * i * 2)));
    }
    for (int i = 0; i <= height; i++) {
      points.add(Offset(center.dx + (spacing * 2) + (spacing * i * 0.285), center.dy + (spacing * height) - (spacing * i * 2)));
    }
    return points;
  }

  static void _drawGuideW(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * 2), center.dy + (spacing * height)),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx - (spacing * 2), center.dy + (spacing * height)),
      Offset(center.dx, center.dy - (spacing * height)),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - (spacing * height)),
      Offset(center.dx + (spacing * 2), center.dy + (spacing * height)),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx + (spacing * 2), center.dy + (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateXPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    for (int i = 0; i <= (width * 2); i++) {
      points.add(Offset(center.dx - (spacing * width) + (spacing * i), center.dy - (spacing * height) + (spacing * i * 1.75)));
    }

    for (int i = 0; i <= (width * 2); i++) {
      points.add(Offset(center.dx + (spacing * width) - (spacing * i), center.dy - (spacing * height) + (spacing * i * 1.75)));
    }
    return points;
  }

  static void _drawGuideX(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateYPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    for (int i = 0; i <= width; i++) {
      points.add(Offset(center.dx - (spacing * width) + (spacing * i), center.dy - (spacing * height) + (spacing * i * 1.75)));
    }

    for (int i = 0; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * width) - (spacing * i), center.dy - (spacing * height) + (spacing * i * 1.75)));
    }

    for (int i = 0; i <= height; i++) {
      points.add(Offset(center.dx, center.dy + (spacing * i)));
    }
    return points;
  }

  static void _drawGuideY(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx, center.dy),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx, center.dy),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx, center.dy + (spacing * height)),
      guidePaint
    );
  }

  static List<Offset> _calculateZPoints(Size size) {
    List<Offset> points = [];
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    for (int i = -width; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy - (spacing * height)));
    }

    for (int i = 0; i <= (width * 2); i++) {
      points.add(Offset(center.dx + (spacing * width) - (spacing * i), center.dy - (spacing * height) + (spacing * i * 1.75)));
    }

    for (int i = -width; i <= width; i++) {
      points.add(Offset(center.dx + (spacing * i), center.dy + (spacing * height)));
    }
    return points;
  }

  static void _drawGuideZ(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final spacing = 20.0;
    final height = 7;
    final width = 4;

    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx + (spacing * width), center.dy - (spacing * height)),
      Offset(center.dx - (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );
    canvas.drawLine(
      Offset(center.dx - (spacing * width), center.dy + (spacing * height)),
      Offset(center.dx + (spacing * width), center.dy + (spacing * height)),
      guidePaint
    );
  }
}

// ============================================
// CLASE PRINCIPAL UNIFICADA
// ============================================
class LetterActivity extends StatelessWidget {
  final String letter;

  const LetterActivity({Key? key, required this.letter}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = LetterConfig.configs[letter];
    if (config == null) {
      return Scaffold(
        body: Center(
          child: Text('Letra $letter no configurada'),
        ),
      );
    }

    return Scaffold(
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
                  letter,
                  style: TextStyle(
                    fontSize: 250,
                    color: Colors.white.withOpacity(0.3),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Center(
                child: LetterPoints(config: config),
              ),
              _buildHomeButton(context),
            ],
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Icon(Icons.home, color: Color(0xFF58CC02), size: 30),
        ),
      ),
    );
  }
}

class LetterPoints extends StatefulWidget {
  final LetterConfig config;

  const LetterPoints({Key? key, required this.config}) : super(key: key);

  @override
  LetterPointsState createState() => LetterPointsState();
}

class LetterPointsState extends State<LetterPoints> with TickerProviderStateMixin {
  late List<bool> touched;
  late List<Offset> points;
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
    points = widget.config.calculatePoints(Size(300, 300));
    touched = List.generate(points.length, (index) => false);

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
      LevelManager.completeActivity('l_${widget.config.letter}');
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
              '¡Has completado la letra ${widget.config.letter} perfectamente!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final nextLetter = await LevelManager.getNextActivity(widget.config.letter);
              if (nextLetter != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LetterActivity(letter: nextLetter),
                  ),
                );
              } else {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            child: Text('Siguiente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: Text('Volver al Menú', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _handleTouch(Offset position) {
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
                  painter: LetterPainter(
                    touched: touched,
                    points: points,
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

class LetterPainter extends CustomPainter {
  final List<bool> touched;
  final List<Offset> points;
  final List<Color> colors;
  final LetterConfig config;

  LetterPainter({
    required this.touched,
    required this.points,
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