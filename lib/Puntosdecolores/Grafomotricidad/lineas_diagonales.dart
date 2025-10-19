import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// MAIN - PUNTO DE ENTRADA DE LA APP DE LÍNEAS DIAGONALES
// ============================================

class LineasDiagonalesLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende a Trazar Líneas Diagonales',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: 'level_selection_lineas_diagonales',
      routes: {
        'level_selection_lineas_diagonales': (context) => LineasDiagonalesLevelSelectionScreen(),
        'linea_diagonal_1': (context) => LineaDiagonalActivity(lineaId: 'linea_diagonal_1'),
        'linea_diagonal_2': (context) => LineaDiagonalActivity(lineaId: 'linea_diagonal_2'),
        'linea_diagonal_3': (context) => LineaDiagonalActivity(lineaId: 'linea_diagonal_3'),
        'linea_diagonal_4': (context) => LineaDiagonalActivity(lineaId: 'linea_diagonal_4'),
        'linea_diagonal_5': (context) => LineaDiagonalActivity(lineaId: 'linea_diagonal_5'),
      },
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN DE NIVELES DE LÍNEAS DIAGONALES
// ============================================
class LineasDiagonalesLevelSelectionScreen extends StatefulWidget {
  const LineasDiagonalesLevelSelectionScreen({super.key});

  @override
  _LineasDiagonalesLevelSelectionScreenState createState() =>
      _LineasDiagonalesLevelSelectionScreenState();
}

class _LineasDiagonalesLevelSelectionScreenState
    extends State<LineasDiagonalesLevelSelectionScreen> with TickerProviderStateMixin {
  Set<String> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  late AnimationController _bounceController;

  final List<LevelData> levels = [
    LevelData(
      title: '1 Línea',
      subtitle: 'Básico',
      icon: Icons.trending_up,
      color: Color(0xFFFF6B35),
      route: 'linea_diagonal_1',
      levelId: 'linea_diagonal_1',
    ),
    LevelData(
      title: '2 Líneas',
      subtitle: 'Intermedio',
      icon: Icons.campaign,
      color: Color(0xFFEC4899),
      route: 'linea_diagonal_2',
      levelId: 'linea_diagonal_2',
    ),
    LevelData(
      title: '3 Líneas',
      subtitle: 'Avanzado',
      icon: Icons.auto_awesome_motion,
      color: Color(0xFF8B5CF6),
      route: 'linea_diagonal_3',
      levelId: 'linea_diagonal_3',
    ),
    LevelData(
      title: '4 Líneas',
      subtitle: 'Experto',
      icon: Icons.animation,
      color: Color(0xFF3B82F6),
      route: 'linea_diagonal_4',
      levelId: 'linea_diagonal_4',
    ),
    LevelData(
      title: '5 Líneas',
      subtitle: 'Maestro',
      icon: Icons.star,
      color: Color(0xFF10B981),
      route: 'linea_diagonal_5',
      levelId: 'linea_diagonal_5',
    ),
  ];

  final int totalLevels = 5;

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
      completedLevels =
          (prefs.getStringList('completed_lineas_diagonales') ?? []).toSet();

      print('🔍 DEBUG: Niveles completados cargados: $completedLevels');

      if (completedLevels.isEmpty) {
        currentLevel = 0;
      } else {
        for (int i = 0; i < totalLevels; i++) {
          if (!completedLevels.contains('linea_diagonal_${i + 1}')) {
            currentLevel = i;
            break;
          }
        }
        if (completedLevels.length == totalLevels) {
          currentLevel = totalLevels - 1;
        }
      }

      print('🎯 DEBUG: Nivel actual: $currentLevel');
      isLoading = false;
    });
  }

  bool isLevelCompleted(int index) {
    return completedLevels.contains(levels[index].levelId);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFFFF6B35),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFFFF6B35),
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
                  'Trazado de Líneas Diagonales',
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
        children: List.generate(levels.length * 2 - 1, (index) {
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
    final isCompleted = isLevelCompleted(levelIndex);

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

  Widget _buildLevelButton(int levelIndex) {
    final level = levels[levelIndex];
    final isActive = levelIndex == currentLevel;
    final isCompleted = isLevelCompleted(levelIndex);
    final isLocked = levelIndex > currentLevel;

    double verticalOffset = 0;
    if (levelIndex % 2 == 1) {
      verticalOffset = 60;
    }

    return Transform.translate(
      offset: Offset(0, verticalOffset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _handleLevelTap(levelIndex),
            child: AnimatedBuilder(
              animation: _bounceController,
              builder: (context, child) {
                double bounceValue = isActive
                    ? sin(_bounceController.value * 2 * pi) * 10
                    : 0;

                return Transform.translate(
                  offset: Offset(0, bounceValue),
                  child: _buildLevelCircle(level, isActive, isCompleted, isLocked, levelIndex),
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
              level.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isLocked ? Colors.grey[600] : level.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCircle(LevelData level, bool isActive, bool isCompleted, bool isLocked, int levelIndex) {
    return Container(
      width: 110,
      height: 110,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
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
          Container(
            decoration: BoxDecoration(
              color: _getButtonColor(level.color, isLocked, isCompleted, isActive),
              shape: BoxShape.circle,
              border: Border.all(
                color: _getBorderColor(level.color, isLocked, isCompleted, isActive),
                width: 7,
              ),
              boxShadow: [
                BoxShadow(
                  color: _getShadowColor(level.color, isLocked, isCompleted, isActive),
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
                  : Icon(
                      level.icon,
                      size: 50,
                      color: isCompleted
                          ? Colors.white
                          : (isActive ? level.color : Colors.white),
                    ),
            ),
          ),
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
                    level.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: level.color,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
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

  void _handleLevelTap(int levelIndex) {
    if (levelIndex > currentLevel) {
      _showLockedDialog(
        context,
        'Completa ${levels[levelIndex - 1].title} primero',
      );
      return;
    }

    Navigator.pushNamed(context, levels[levelIndex].route)
        .then((_) => _loadProgress());
  }

  void _showLockedDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.lock, color: Color(0xFFFF4B4B), size: 30),
              SizedBox(width: 10),
              Text('Nivel Bloqueado'),
            ],
          ),
          content: Text(
            message,
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: Color(0xFFFF6B35),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Entendido',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        );
      },
    );
  }
}

class LevelData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  final String levelId;

  LevelData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
    required this.levelId,
  });
}

// ============================================
// LEVEL MANAGER CON PERSISTENCIA PARA LÍNEAS DIAGONALES
// ============================================
class LineaDiagonalLevelManager {
  static Future<void> completeActivity(String activityId) async {
    print('✅ Actividad de línea diagonal completada: $activityId');
    final prefs = await SharedPreferences.getInstance();

    List<String> completed = prefs.getStringList('completed_lineas_diagonales') ?? [];
    if (!completed.contains(activityId)) {
      completed.add(activityId);
      await prefs.setStringList('completed_lineas_diagonales', completed);
      print('💾 Guardado exitoso. Total completados: ${completed.length}');
      print('📋 Lista completa: $completed');
    } else {
      print('ℹ️ Actividad ya estaba completada');
    }
  }

  static Future<String?> getNextActivity(String currentLineaId) async {
    final lineas = [
      'linea_diagonal_1', 
      'linea_diagonal_2', 
      'linea_diagonal_3', 
      'linea_diagonal_4',
      'linea_diagonal_5'
    ];
    final currentIndex = lineas.indexOf(currentLineaId);
    
    print('🔍 Buscando siguiente actividad después de: $currentLineaId (índice: $currentIndex)');
    
    if (currentIndex != -1 && currentIndex < lineas.length - 1) {
      final nextActivity = lineas[currentIndex + 1];
      print('➡️ Siguiente actividad: $nextActivity');
      return nextActivity;
    }
    
    print('🏁 No hay más actividades');
    return null;
  }
}

// ============================================
// CONFIGURACIÓN DE LÍNEAS DIAGONALES
// ============================================
class LineaDiagonalConfig {
  final String lineaId;
  final String displayName;
  final int numeroLineas;
  final int puntosPorLinea;
  final List<Color> gradientColors;
  final List<List<Color>> lineColors;
  final double separacionEntreLineas;
  final double angulo;

  LineaDiagonalConfig({
    required this.lineaId,
    required this.displayName,
    required this.numeroLineas,
    required this.puntosPorLinea,
    required this.gradientColors,
    required this.lineColors,
    required this.separacionEntreLineas,
    required this.angulo,
  });

  static final Map<String, LineaDiagonalConfig> configs = {
    'linea_diagonal_1': LineaDiagonalConfig(
      lineaId: 'linea_diagonal_1',
      displayName: '1 Línea Diagonal',
      numeroLineas: 1,
      puntosPorLinea: 16,
      gradientColors: [Colors.orange[200]!, Colors.pinkAccent[100]!],
      lineColors: [[Colors.red, Colors.blue, Colors.green]],
      separacionEntreLineas: 0,
      angulo: pi / 4,
    ),
    'linea_diagonal_2': LineaDiagonalConfig(
      lineaId: 'linea_diagonal_2',
      displayName: '2 Líneas Diagonales',
      numeroLineas: 2,
      puntosPorLinea: 13,
      gradientColors: [Colors.orange[200]!, Colors.purpleAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
      ],
      separacionEntreLineas: 80.0,
      angulo: pi / 4,
    ),
    'linea_diagonal_3': LineaDiagonalConfig(
      lineaId: 'linea_diagonal_3',
      displayName: '3 Líneas Diagonales',
      numeroLineas: 3,
      puntosPorLinea: 13,
      gradientColors: [Colors.orange[200]!, Colors.blueAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.lime],
      ],
      separacionEntreLineas: 70.0,
      angulo: pi / 4,
    ),
    'linea_diagonal_4': LineaDiagonalConfig(
      lineaId: 'linea_diagonal_4',
      displayName: '4 Líneas Diagonales',
      numeroLineas: 4,
      puntosPorLinea: 20,
      gradientColors: [Colors.orange[200]!, Colors.greenAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.lime],
        [Colors.purple, Colors.purpleAccent, Colors.deepPurple],
      ],
      separacionEntreLineas: 60.0,
      angulo: pi / 4,
    ),
    'linea_diagonal_5': LineaDiagonalConfig(
      lineaId: 'linea_diagonal_5',
      displayName: '5 Líneas Diagonales',
      numeroLineas: 5,
      puntosPorLinea: 18,
      gradientColors: [Colors.orange[200]!, Colors.cyanAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.lime],
        [Colors.purple, Colors.purpleAccent, Colors.deepPurple],
        [Colors.orange, Colors.deepOrange, Colors.amber],
      ],
      separacionEntreLineas: 50.0,
      angulo: pi / 4,
    ),
  };
}

// ============================================
// CLASE PRINCIPAL DE LA ACTIVIDAD DE LÍNEAS DIAGONALES
// ============================================
class LineaDiagonalActivity extends StatelessWidget {
  final String lineaId;

  const LineaDiagonalActivity({Key? key, required this.lineaId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = LineaDiagonalConfig.configs[lineaId];
    if (config == null) {
      return Scaffold(
        body: Center(
          child: Text('Línea $lineaId no configurada'),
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
                child: LineaDiagonalPoints(config: config),
              ),
              _buildHomeButton(context),
              _buildInstructions(config),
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

  Widget _buildInstructions(LineaDiagonalConfig config) {
    return Positioned(
      top: 30,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            config.numeroLineas == 1
                ? "¡Toca todos los puntos en orden para completar la línea diagonal!"
                : "¡Toca todos los puntos en orden para completar las ${config.numeroLineas} líneas diagonales!",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepOrange[800],
            ),
          ),
        ),
      ),
    );
  }
}

class LineaDiagonalPoints extends StatefulWidget {
  final LineaDiagonalConfig config;

  const LineaDiagonalPoints({Key? key, required this.config}) : super(key: key);

  @override
  LineaDiagonalPointsState createState() => LineaDiagonalPointsState();
}

class LineaDiagonalPointsState extends State<LineaDiagonalPoints>
    with TickerProviderStateMixin {
  List<Offset> puntos = [];
  List<bool> touched = [];
  int currentIndex = 0;
  bool completado = false;
  late ConfettiController _confettiController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final AudioPlayer _audioPlayer =
      AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  bool _pointsInitialized = false;

  final List<Color> confettiColors = [
    Colors.red, Colors.blue, Colors.green, Colors.yellow,
    Colors.orange, Colors.purple, Colors.pink, Colors.teal,
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: Duration(seconds: 5));
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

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
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.resume();
    } catch (e) {
      print('Error al reproducir sonido: $e');
      try {
        await _audioPlayer.play(AssetSource('sounds/burbujas.mp3'));
      } catch (e2) {
        print('Error al reproducir sonido (intento 2): $e2');
      }
    }
  }

  void _generarPuntosLineas(Size screenSize) {
    puntos.clear();
    touched.clear();

    double lineLength = 400.0;
    double separacionPuntos = lineLength / (widget.config.puntosPorLinea - 1);
    
    final double centerX = screenSize.width / 2;
    final double centerY = screenSize.height / 2;
    
    final double totalDesplazamiento = (widget.config.numeroLineas - 1) * widget.config.separacionEntreLineas;
    final double startOffset = -totalDesplazamiento / 2;

    for (int linea = 0; linea < widget.config.numeroLineas; linea++) {
      final double desplazamiento = startOffset + (linea * widget.config.separacionEntreLineas);
      
      final double perpX = -sin(widget.config.angulo) * desplazamiento;
      final double perpY = cos(widget.config.angulo) * desplazamiento;
      
      final double startX = centerX - (lineLength / 2) * cos(widget.config.angulo) + perpX;
      final double startY = centerY - (lineLength / 2) * sin(widget.config.angulo) + perpY;
      
      for (int i = 0; i < widget.config.puntosPorLinea; i++) {
        double progress = i / (widget.config.puntosPorLinea - 1);
        double x = startX + (lineLength * progress) * cos(widget.config.angulo);
        double y = startY + (lineLength * progress) * sin(widget.config.angulo);
        puntos.add(Offset(x, y));
        touched.add(false);
      }
    }

    setState(() {
      currentIndex = 0;
      completado = false;
    });
  }

  void _manejarToque(Offset posicion) {
    if (completado || currentIndex >= puntos.length) return;

    Offset currentPoint = puntos[currentIndex];
    if ((posicion - currentPoint).distance < 25.0) {
      setState(() {
        touched[currentIndex] = true;
        currentIndex++;
      });

      _playBubbleSound();

      if (currentIndex == puntos.length) {
        completado = true;
        _confettiController.play();
        
        // CORRECCIÓN: Usar directamente el lineaId del config
        print('🎉 Completando actividad: ${widget.config.lineaId}');
        LineaDiagonalLevelManager.completeActivity(widget.config.lineaId);
        
        Future.delayed(Duration(seconds: 3), _showCompletionDialog);
      }

      HapticFeedback.lightImpact();
    }
  }

  void _showCompletionDialog() async {
  // Verificar si es la última actividad
  final nextActivity = await LineaDiagonalLevelManager.getNextActivity(widget.config.lineaId);
  final isLastLevel = nextActivity == null;
  
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        isLastLevel ? '🎊 ¡INCREÍBLE! 🎊' : '🎉 ¡Fantástico! 🎉',
        style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isLastLevel ? Colors.purple[700] : Colors.green[700]),
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLastLevel ? Icons.emoji_events : Icons.star, 
            color: isLastLevel ? Colors.amber[600] : Colors.amber, 
            size: 80
          ),
          SizedBox(height: 15),
          Text(
            isLastLevel 
                ? '¡Has completado TODAS las actividades de líneas diagonales!\n\n¡Eres un maestro del trazado!'
                : widget.config.numeroLineas == 1
                    ? '¡Has completado esta actividad de línea diagonal!'
                    : '¡Has trazado correctamente ${widget.config.numeroLineas} líneas diagonales!',
            style: TextStyle(
              fontSize: isLastLevel ? 22 : 20, 
              fontWeight: FontWeight.bold
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        if (!isLastLevel)
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              final nextActivity = await LineaDiagonalLevelManager.getNextActivity(widget.config.lineaId);
              
              if (nextActivity != null) {
                print('🚀 Navegando a siguiente actividad: $nextActivity');
                Navigator.of(context).pushReplacementNamed(nextActivity);
              } else {
                print('🏁 No hay siguiente actividad, volviendo al menú');
                Navigator.of(context).pop();
              }
            },
            style: TextButton.styleFrom(
              backgroundColor: Colors.green,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Siguiente Actividad',
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            // CORRECCIÓN: En la última actividad, volver al lobby de grafomotricidad
            if (isLastLevel) {
              Navigator.of(context).pushReplacementNamed('lobby_grafomotricidad');
            } else {
              Navigator.of(context).pop();
            }
          },
          style: TextButton.styleFrom(
            backgroundColor: isLastLevel ? Colors.purple : Colors.grey[600],
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            isLastLevel ? '🏠 Volver al Lobby' : 'Volver al Menú', 
            style: TextStyle(
              fontSize: isLastLevel ? 18 : 16,
              fontWeight: isLastLevel ? FontWeight.bold : FontWeight.normal,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    if (!_pointsInitialized && screenSize.width != 0) {
      _generarPuntosLineas(screenSize);
      _pointsInitialized = true;
    }

    if (puntos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return GestureDetector(
          onPanUpdate: (details) => _manejarToque(details.localPosition),
          onPanStart: (details) => _manejarToque(details.localPosition),
          onTapDown: (details) => _manejarToque(details.localPosition),
          child: Stack(
            children: [
              CustomPaint(
                size: Size.infinite,
                painter: LineaDiagonalPainter(
                  puntos: puntos,
                  touched: touched,
                  currentIndex: currentIndex,
                  pulseValue: _pulseAnimation.value,
                  config: widget.config,
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  numberOfParticles: 200,
                  emissionFrequency: 0.3,
                  colors: confettiColors,
                  gravity: 0.1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class LineaDiagonalPainter extends CustomPainter {
  final List<Offset> puntos;
  final List<bool> touched;
  final int currentIndex;
  final double pulseValue;
  final LineaDiagonalConfig config;

  LineaDiagonalPainter({
    required this.puntos,
    required this.touched,
    required this.currentIndex,
    required this.pulseValue,
    required this.config,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final puntosPorLinea = config.puntosPorLinea;
    final numeroLineas = config.numeroLineas;

    // Dibujar líneas base diagonales
    for (int linea = 0; linea < numeroLineas; linea++) {
      final inicio = linea * puntosPorLinea;
      final fin = (linea + 1) * puntosPorLinea;
      final puntosLinea = puntos.sublist(inicio, min(fin, puntos.length));

      if (puntosLinea.isNotEmpty) {
        final pinturaBase = Paint()
          ..color = Colors.white.withOpacity(0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round;

        final path = Path()..moveTo(puntosLinea.first.dx, puntosLinea.first.dy);
        for (final punto in puntosLinea.skip(1)) {
          path.lineTo(punto.dx, punto.dy);
        }
        canvas.drawPath(path, pinturaBase);

        int puntosCompletadosEnLinea = 0;
        for (int i = inicio; i < min(currentIndex, fin); i++) {
          puntosCompletadosEnLinea++;
        }

        if (puntosCompletadosEnLinea > 0) {
          final coloresLinea = config.lineColors[linea % config.lineColors.length];
          
          final pinturaCompletado = Paint()
            ..color = coloresLinea[0]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round;

          final pathCompleted = Path()
            ..moveTo(puntosLinea.first.dx, puntosLinea.first.dy);
          for (int i = 1; i < puntosCompletadosEnLinea; i++) {
            pathCompleted.lineTo(puntosLinea[i].dx, puntosLinea[i].dy);
          }

          canvas.drawPath(pathCompleted, pinturaCompletado);
        }
      }
    }

    // Dibujar puntos
    for (int i = 0; i < puntos.length; i++) {
      final lineaDelPunto = i ~/ puntosPorLinea;
      final coloresLinea = config.lineColors[lineaDelPunto % config.lineColors.length];

      Color pointColor;
      double pointSize;

      if (touched[i]) {
        pointColor = coloresLinea[i % coloresLinea.length];
        pointSize = 12;
      } else if (i == currentIndex) {
        pointColor = Colors.amber;
        pointSize = 16 + (4 * pulseValue);
      } else {
        pointColor = Colors.orange[300]!;
        pointSize = 10;
      }

      final shadowPaint = Paint()
        ..color = Colors.black26
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(
        Offset(puntos[i].dx + 1, puntos[i].dy + 1),
        pointSize,
        shadowPaint,
      );

      final paint = Paint()..color = pointColor;
      canvas.drawCircle(puntos[i], pointSize, paint);

      if (touched[i] || i == currentIndex) {
        final highlightPaint = Paint()
          ..color = Colors.white.withOpacity(0.6);
        canvas.drawCircle(
          Offset(puntos[i].dx - 2, puntos[i].dy - 2),
          pointSize * 0.4,
          highlightPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant LineaDiagonalPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex ||
        oldDelegate.pulseValue != pulseValue;
  }
}