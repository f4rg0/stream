import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lineas_horizontales.dart';

// ============================================
// MAIN - PUNTO DE ENTRADA DE LA APP DE LÍNEAS VERTICALES
// ============================================

class LineasVerticalesLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende a Trazar Líneas Verticales',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: 'level_selection_lineas_verticales',
      routes: {
        'level_selection_lineas_verticales': (context) => LineasVerticalesLevelSelectionScreen(),
        'linea_vertical_1': (context) => LineaVerticalActivity(linea: 'Linea Vertical 1'),
        'linea_vertical_2': (context) => LineaVerticalActivity(linea: 'Linea Vertical 2'),
        'linea_vertical_3': (context) => LineaVerticalActivity(linea: 'Linea Vertical 3'),
        'linea_vertical_4': (context) => LineaVerticalActivity(linea: 'Linea Vertical 4'),
        'linea_vertical_5': (context) => LineaVerticalActivity(linea: 'Linea Vertical 5'),
      },
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN DE NIVELES DE LÍNEAS VERTICALES
// ============================================
class LineasVerticalesLevelSelectionScreen extends StatefulWidget {
  const LineasVerticalesLevelSelectionScreen({super.key});

  @override
  _LineasVerticalesLevelSelectionScreenState createState() =>
      _LineasVerticalesLevelSelectionScreenState();
}

class _LineasVerticalesLevelSelectionScreenState
    extends State<LineasVerticalesLevelSelectionScreen> with TickerProviderStateMixin {
  Set<String> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  late AnimationController _bounceController;

  final List<LevelData> levels = [
    LevelData(
      title: '1 Línea',
      subtitle: 'Básico',
      icon: Icons.vertical_align_center,
      color: Color(0xFFEC4899),
      route: 'linea_vertical_1',
      levelId: 'linea_vertical_1',
    ),
    LevelData(
      title: '2 Líneas',
      subtitle: 'Intermedio',
      icon: Icons.view_column,
      color: Color(0xFF8B5CF6),
      route: 'linea_vertical_2',
      levelId: 'linea_vertical_2',
    ),
    LevelData(
      title: '3 Líneas',
      subtitle: 'Avanzado',
      icon: Icons.view_column_outlined,
      color: Color(0xFF3B82F6),
      route: 'linea_vertical_3',
      levelId: 'linea_vertical_3',
    ),
    LevelData(
      title: '4 Líneas',
      subtitle: 'Experto',
      icon: Icons.view_comfy,
      color: Color(0xFF10B981),
      route: 'linea_vertical_4',
      levelId: 'linea_vertical_4',
    ),
    LevelData(
      title: '5 Líneas',
      subtitle: 'Maestro',
      icon: Icons.grid_on,
      color: Color(0xFFFF6B35),
      route: 'linea_vertical_5',
      levelId: 'linea_vertical_5',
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
          (prefs.getStringList('completed_lineas_verticales') ?? []).toSet();

      if (completedLevels.isEmpty) {
        currentLevel = 0;
      } else {
        for (int i = 0; i < totalLevels; i++) {
          if (!completedLevels.contains('linea_vertical_${i + 1}')) {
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

  bool isLevelCompleted(int index) {
    return completedLevels.contains(levels[index].levelId);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Color(0xFF3B82F6),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFF3B82F6),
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
                  'Trazado de Líneas Verticales',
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
                backgroundColor: Color(0xFF3B82F6),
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

// ============================================
// LEVEL MANAGER CON PERSISTENCIA PARA LÍNEAS VERTICALES
// ============================================
class LineaVerticalLevelManager {
  static Future<void> completeActivity(String activityName) async {
    print('✅ Actividad de línea vertical completada: $activityName');
    final prefs = await SharedPreferences.getInstance();

    List<String> completed = prefs.getStringList('completed_lineas_verticales') ?? [];
    if (!completed.contains(activityName)) {
      completed.add(activityName);
      await prefs.setStringList('completed_lineas_verticales', completed);
    }
  }

  static Future<String?> getNextActivity(String currentLinea) async {
    final lineas = [
      'linea_vertical_1', 
      'linea_vertical_2', 
      'linea_vertical_3', 
      'linea_vertical_4',
      'linea_vertical_5'
    ];
    final currentIndex = lineas.indexOf(currentLinea.toLowerCase().replaceAll(' ', '_'));
    
    if (currentIndex != -1 && currentIndex < lineas.length - 1) {
      return lineas[currentIndex + 1];
    }
    return null;
  }
}

// ============================================
// CONFIGURACIÓN DE LÍNEAS VERTICALES
// ============================================
class LineaVerticalConfig {
  final String linea;
  final int numeroLineas;
  final int puntosPorLinea;
  final List<Color> gradientColors;
  final List<List<Color>> lineColors;
  final double separacionHorizontal;

  LineaVerticalConfig({
    required this.linea,
    required this.numeroLineas,
    required this.puntosPorLinea,
    required this.gradientColors,
    required this.lineColors,
    required this.separacionHorizontal,
  });

  static final Map<String, LineaVerticalConfig> configs = {
    'Linea Vertical 1': LineaVerticalConfig(
      linea: 'Linea Vertical 1',
      numeroLineas: 1,
      puntosPorLinea: 16,
      gradientColors: [Colors.lightBlue[200]!, Colors.greenAccent[100]!],
      lineColors: [[Colors.red, Colors.blue, Colors.green]],
      separacionHorizontal: 0,
    ),
    'Linea Vertical 2': LineaVerticalConfig(
      linea: 'Linea Vertical 2',
      numeroLineas: 2,
      puntosPorLinea: 13,
      gradientColors: [Colors.lightBlue[200]!, Colors.greenAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
      ],
      separacionHorizontal: 120.0,
    ),
    'Linea Vertical 3': LineaVerticalConfig(
      linea: 'Linea Vertical 3',
      numeroLineas: 3,
      puntosPorLinea: 13,
      gradientColors: [Colors.lightBlue[200]!, Colors.purpleAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.lime],
      ],
      separacionHorizontal: 100.0,
    ),
    'Linea Vertical 4': LineaVerticalConfig(
      linea: 'Linea Vertical 4',
      numeroLineas: 4,
      puntosPorLinea: 24,
      gradientColors: [Colors.lightBlue[200]!, Colors.purpleAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.lime],
        [Colors.purple, Colors.purpleAccent, Colors.deepPurple],
      ],
      separacionHorizontal: 80.0,
    ),
    'Linea Vertical 5': LineaVerticalConfig(
      linea: 'Linea Vertical 5',
      numeroLineas: 5,
      puntosPorLinea: 20,
      gradientColors: [Colors.lightBlue[200]!, Colors.orangeAccent[100]!],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.lime],
        [Colors.purple, Colors.purpleAccent, Colors.deepPurple],
        [Colors.orange, Colors.deepOrange, Colors.amber],
      ],
      separacionHorizontal: 70.0,
    ),
  };
}

// ============================================
// CLASE PRINCIPAL DE LA ACTIVIDAD DE LÍNEAS VERTICALES
// ============================================
class LineaVerticalActivity extends StatelessWidget {
  final String linea;

  const LineaVerticalActivity({Key? key, required this.linea}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = LineaVerticalConfig.configs[linea];
    if (config == null) {
      return Scaffold(
        body: Center(
          child: Text('Línea $linea no configurada'),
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
                child: LineaVerticalPoints(config: config),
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

  Widget _buildInstructions(LineaVerticalConfig config) {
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
                ? "¡Toca todos los puntos en orden para completar la línea vertical!"
                : "¡Toca todos los puntos en orden para completar las ${config.numeroLineas} líneas verticales!",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
        ),
      ),
    );
  }
}

class LineaVerticalPoints extends StatefulWidget {
  final LineaVerticalConfig config;

  const LineaVerticalPoints({Key? key, required this.config}) : super(key: key);

  @override
  LineaVerticalPointsState createState() => LineaVerticalPointsState();
}

class LineaVerticalPointsState extends State<LineaVerticalPoints>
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

    double separacionPuntos = 40.0;
    double lineHeight = 500.0;
    
    // Ajustar altura según el número de líneas
    if (widget.config.numeroLineas >= 4) {
      lineHeight = 500.0 * 0.8;
      separacionPuntos = lineHeight / (widget.config.puntosPorLinea - 1);
    }
    
    final double totalWidth = (widget.config.numeroLineas - 1) * widget.config.separacionHorizontal;
    final double startX = (screenSize.width - totalWidth) / 2;
    final double startY = (screenSize.height - lineHeight) / 2;

    for (int linea = 0; linea < widget.config.numeroLineas; linea++) {
      double x = startX + (linea * widget.config.separacionHorizontal);
      for (int i = 0; i < widget.config.puntosPorLinea; i++) {
        double y = startY + (i * separacionPuntos);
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
        LineaVerticalLevelManager.completeActivity(
            widget.config.linea.toLowerCase().replaceAll(' ', '_'));
        Future.delayed(Duration(seconds: 3), _showCompletionDialog);
      }

      HapticFeedback.lightImpact();
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🎉 ¡Fantástico! 🎉',
          style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.green[700]),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.amber, size: 80),
            SizedBox(height: 15),
            Text(
              widget.config.numeroLineas == 1
                  ? '¡Has completado la línea vertical!'
                  : '¡Has completado las ${widget.config.numeroLineas} líneas verticales!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final nextActivity =
                  await LineaVerticalLevelManager.getNextActivity(widget.config.linea);
              if (nextActivity != null) {
                Navigator.of(context).pushReplacementNamed(nextActivity);
              } else {
                Navigator.of(context).pop();
              }
            },
            child: Text('Siguiente Actividad',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                painter: LineaVerticalPainter(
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

class LineaVerticalPainter extends CustomPainter {
  final List<Offset> puntos;
  final List<bool> touched;
  final int currentIndex;
  final double pulseValue;
  final LineaVerticalConfig config;

  LineaVerticalPainter({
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

    // Dibujar líneas base verticales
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

        // Dibujar progreso completado
        int puntosCompletadosEnLinea = 0;
        for (int i = inicio; i < min(currentIndex, fin); i++) {
          puntosCompletadosEnLinea++;
        }

        if (puntosCompletadosEnLinea > 0) {
          final coloresLinea = config.lineColors[linea % config.lineColors.length];
          final pathCompleted = Path()
            ..moveTo(puntosLinea.first.dx, puntosLinea.first.dy);
          for (int i = 1; i < puntosCompletadosEnLinea; i++) {
            pathCompleted.lineTo(puntosLinea[i].dx, puntosLinea[i].dy);
          }

           final pinturaCompletado = Paint()
            ..color = coloresLinea[0]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round;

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
        pointColor = Colors.blue[300]!;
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
  bool shouldRepaint(covariant LineaVerticalPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex ||
        oldDelegate.pulseValue != pulseValue;
  }
}