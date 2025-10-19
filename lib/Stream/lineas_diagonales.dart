import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================
// MAIN
// ============================================
class LineasDiagonalesLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende a Trazar Diagonales',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
      ),
      initialRoute: 'level_selection_diagonales',
      routes: {
        'level_selection_diagonales': (context) => LevelSelectionScreen(),
        'linea_diagonal_1': (context) => LineaDiagonalActivity(linea: 'Linea Diagonal 1'),
        'linea_diagonal_2': (context) => LineaDiagonalActivity(linea: 'Linea Diagonal 2'),
        'linea_diagonal_3': (context) => LineaDiagonalActivity(linea: 'Linea Diagonal 3'),
        'linea_diagonal_4': (context) => LineaDiagonalActivity(linea: 'Linea Diagonal 4'),
      },
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN SIMPLIFICADA
// ============================================
class LevelSelectionScreen extends StatefulWidget {
  @override
  _LevelSelectionScreenState createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  Set<String> completedLevels = {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      completedLevels = (prefs.getStringList('completed_lineas_diagonales') ?? []).toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue[50],
      appBar: AppBar(
        title: Text('Líneas Diagonales'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Selecciona un nivel',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 40),
            _buildLevelButton('1 Línea Diagonal', 'linea_diagonal_1'),
            _buildLevelButton('2 Líneas Diagonales', 'linea_diagonal_2'),
            _buildLevelButton('3 Líneas Diagonales', 'linea_diagonal_3'),
            _buildLevelButton('4 Líneas Diagonales', 'linea_diagonal_4'),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelButton(String title, String route) {
    final isCompleted = completedLevels.contains(route);
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushNamed(context, route).then((_) => _loadProgress());
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isCompleted ? Colors.green : Colors.blue,
          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCompleted) ...[
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
            ],
            Text(
              title,
              style: TextStyle(fontSize: 20, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// LEVEL MANAGER
// ============================================
class LineaDiagonalLevelManager {
  static Future<void> completeActivity(String activityName) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> completed = prefs.getStringList('completed_lineas_diagonales') ?? [];
    if (!completed.contains(activityName)) {
      completed.add(activityName);
      await prefs.setStringList('completed_lineas_diagonales', completed);
    }
    if (completed.length >= 4) {
      await prefs.setBool('diagonales_completed', true);
    }
  }

  static Future<String?> getNextActivity(String currentLinea) async {
    final lineas = ['linea_diagonal_1', 'linea_diagonal_2', 'linea_diagonal_3', 'linea_diagonal_4'];
    final currentIndex = lineas.indexOf(currentLinea.toLowerCase().replaceAll(' ', '_'));
    if (currentIndex != -1 && currentIndex < lineas.length - 1) {
      return lineas[currentIndex + 1];
    }
    return null;
  }
}

// ============================================
// CONFIGURACIÓN
// ============================================
class LineaDiagonalConfig {
  final String linea;
  final int numeroLineas;
  final int puntosPorLinea;
  final List<Color> gradientColors;
  final List<List<Color>> lineColors;
  final double separacionVerticalLineas;

  LineaDiagonalConfig({
    required this.linea,
    required this.numeroLineas,
    required this.puntosPorLinea,
    required this.gradientColors,
    required this.lineColors,
    required this.separacionVerticalLineas,
  });

  static final Map<String, LineaDiagonalConfig> configs = {
    'Linea Diagonal 1': LineaDiagonalConfig(
      linea: 'Linea Diagonal 1',
      numeroLineas: 1,
      puntosPorLinea: 20,
      gradientColors: [Colors.lightBlue[200]!, Colors.purpleAccent[100]!],
      lineColors: [[Colors.blue, Colors.lightBlue, Colors.cyan]],
      separacionVerticalLineas: 0,
    ),
    'Linea Diagonal 2': LineaDiagonalConfig(
      linea: 'Linea Diagonal 2',
      numeroLineas: 2,
      puntosPorLinea: 20,
      gradientColors: [Colors.white, Colors.white],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
      ],
      separacionVerticalLineas: 150.0,
    ),
    'Linea Diagonal 3': LineaDiagonalConfig(
      linea: 'Linea Diagonal 3',
      numeroLineas: 3,
      puntosPorLinea: 20,
      gradientColors: [Colors.white, Colors.white],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.teal],
      ],
      separacionVerticalLineas: 120.0,
    ),
    'Linea Diagonal 4': LineaDiagonalConfig(
      linea: 'Linea Diagonal 4',
      numeroLineas: 4,
      puntosPorLinea: 20,
      gradientColors: [Colors.white, Colors.white],
      lineColors: [
        [Colors.red, Colors.redAccent, Colors.deepOrange],
        [Colors.blue, Colors.lightBlue, Colors.cyan],
        [Colors.green, Colors.lightGreen, Colors.teal],
        [Colors.purple, Colors.purpleAccent, Colors.deepPurple],
      ],
      separacionVerticalLineas: 90.0,
    ),
  };
}

// ============================================
// ACTIVIDAD
// ============================================
class LineaDiagonalActivity extends StatelessWidget {
  final String linea;

  const LineaDiagonalActivity({Key? key, required this.linea}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = LineaDiagonalConfig.configs[linea];
    if (config == null) {
      return Scaffold(body: Center(child: Text('Error: configuración no encontrada')));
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
              // Fondo decorativo solo para nivel 1
              if (config.numeroLineas == 1)
                Center(
                  child: Transform.rotate(
                    angle: -pi / 6,
                    child: Text(
                      "\\",
                      style: TextStyle(
                        fontSize: 250,
                        color: Colors.white.withOpacity(0.3),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              LineaDiagonalPoints(config: config),
              Positioned(
                top: 20,
                left: 20,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: config.numeroLineas == 1 ? Colors.yellow : Colors.blue[300],
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(Icons.home, color: Colors.white, size: 30),
                  ),
                ),
              ),
              if (config.numeroLineas == 1)
                Positioned(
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
                        '¡Completa la línea diagonal!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                    ),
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
// WIDGET DE PUNTOS
// ============================================
class LineaDiagonalPoints extends StatefulWidget {
  final LineaDiagonalConfig config;

  const LineaDiagonalPoints({Key? key, required this.config}) : super(key: key);

  @override
  LineaDiagonalPointsState createState() => LineaDiagonalPointsState();
}

class LineaDiagonalPointsState extends State<LineaDiagonalPoints> with TickerProviderStateMixin {
  List<Offset> puntos = [];
  List<bool> touched = [];
  int currentIndex = 0;
  bool completado = false;
  late ConfettiController _confettiController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  bool _pointsInitialized = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: Duration(seconds: 5));
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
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
      try {
        await _audioPlayer.play(AssetSource('sounds/burbujas.mp3'));
      } catch (e2) {
        print('Error al reproducir sonido: $e2');
      }
    }
  }

  void _generarPuntosDiagonales(Size screenSize) {
    puntos.clear();
    touched.clear();

    const double separacionPuntos = 30.0;
    const double angle = 30 * pi / 180;
    
    final List<Offset> tempPuntos = [];

    // Generar puntos para cada línea diagonal
    for (int linea = 0; linea < widget.config.numeroLineas; linea++) {
      double startY = linea * widget.config.separacionVerticalLineas;
      
      for (int i = 0; i < widget.config.puntosPorLinea; i++) {
        double x = i * separacionPuntos * cos(angle);
        double y = startY + (i * separacionPuntos * sin(angle));
        tempPuntos.add(Offset(x, y));
      }
    }

    if (tempPuntos.isEmpty) return;

    // Calcular bounding box
    double minX = tempPuntos.first.dx, maxX = tempPuntos.first.dx;
    double minY = tempPuntos.first.dy, maxY = tempPuntos.first.dy;

    for (final point in tempPuntos) {
      minX = min(minX, point.dx);
      maxX = max(maxX, point.dx);
      minY = min(minY, point.dy);
      maxY = max(maxY, point.dy);
    }

    final double drawingWidth = maxX - minX;
    final double drawingHeight = maxY - minY;

    // Centrar en la pantalla
    final double offsetX = (screenSize.width - drawingWidth) / 2 - minX;
    final double offsetY = (screenSize.height - drawingHeight) / 2 - minY;

    setState(() {
      puntos = tempPuntos.map((p) => p.translate(offsetX, offsetY)).toList();
      touched = List<bool>.filled(puntos.length, false);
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
      HapticFeedback.lightImpact();

      if (currentIndex == puntos.length) {
        completado = true;
        _confettiController.play();
        LineaDiagonalLevelManager.completeActivity(
            widget.config.linea.toLowerCase().replaceAll(' ', '_'));
        Future.delayed(Duration(seconds: 3), _showCompletionDialog);
      }
    }
  }

  void _showCompletionDialog() {
    final messages = {
      1: '¡Has completado la línea diagonal!',
      2: '¡Has completado las dos líneas diagonales!',
      3: '¡Has completado las tres líneas diagonales!',
      4: '¡Has completado las cuatro líneas diagonales!',
    };

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          widget.config.numeroLineas == 1 ? '🎉 ¡Fantástico! 🎉' : '🎉 ¡Excelente! 🎉',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green[700]),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.amber, size: 80),
            SizedBox(height: 15),
            Text(
              messages[widget.config.numeroLineas] ?? '¡Completado!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final nextActivity = await LineaDiagonalLevelManager.getNextActivity(widget.config.linea);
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

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    if (!_pointsInitialized && screenSize.width > 0) {
      _generarPuntosDiagonales(screenSize);
      _pointsInitialized = true;
    }

    if (puntos.isEmpty) {
      return Center(child: CircularProgressIndicator());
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
                  colors: [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.purple, Colors.orange, Colors.pink, Colors.teal],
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

// ============================================
// PAINTER
// ============================================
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
    final numeroLineas = puntos.length ~/ puntosPorLinea;

    // Dibujar cada línea diagonal
    for (int linea = 0; linea < numeroLineas; linea++) {
      final inicio = linea * puntosPorLinea;
      final fin = (linea + 1) * puntosPorLinea;
      final puntosLinea = puntos.sublist(inicio, min(fin, puntos.length));
      final coloresLinea = config.lineColors[linea % config.lineColors.length];

      if (puntosLinea.isEmpty) continue;

      // Línea base (gris claro o blanca)
      final paintBase = Paint()
        ..color = config.numeroLineas == 1 ? Colors.white.withOpacity(0.5) : Colors.grey[300]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round;

      final pathBase = Path()..moveTo(puntosLinea.first.dx, puntosLinea.first.dy);
      for (int i = 1; i < puntosLinea.length; i++) {
        pathBase.lineTo(puntosLinea[i].dx, puntosLinea[i].dy);
      }
      canvas.drawPath(pathBase, paintBase);

      // Línea de progreso (color)
      int puntosCompletadosEnLinea = 0;
      for (int i = inicio; i < min(currentIndex, fin); i++) {
        puntosCompletadosEnLinea++;
      }

      if (puntosCompletadosEnLinea > 1) {
        final paintProgress = Paint()
          ..shader = LinearGradient(
            colors: [coloresLinea[0], coloresLinea[2]],
          ).createShader(Rect.fromPoints(
            puntosLinea.first,
            puntosLinea[puntosCompletadosEnLinea - 1],
          ))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round;

        final pathProgress = Path()..moveTo(puntosLinea.first.dx, puntosLinea.first.dy);
        for (int i = 1; i < puntosCompletadosEnLinea; i++) {
          pathProgress.lineTo(puntosLinea[i].dx, puntosLinea[i].dy);
        }
        canvas.drawPath(pathProgress, paintProgress);
      }
    }

    // Dibujar puntos
    for (int i = 0; i < puntos.length; i++) {
      final lineaDelPunto = i ~/ puntosPorLinea;
      final coloresLinea = config.lineColors[lineaDelPunto % config.lineColors.length];

      double radius;
      Color color;

      if (touched[i]) {
        radius = 14;
        color = coloresLinea[1];
      } else if (i == currentIndex) {
        radius = 18 * pulseValue;
        color = Colors.amber;
      } else {
        radius = 12;
        color = config.numeroLineas == 1 ? Colors.blue[200]! : Colors.grey[400]!;
      }

      // Sombra
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.1)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, config.numeroLineas == 1 ? 3 : 4);
      canvas.drawCircle(
        Offset(puntos[i].dx + 2, puntos[i].dy + 2),
        radius,
        shadowPaint,
      );

      // Punto
      canvas.drawCircle(puntos[i], radius, Paint()..color = color);

      // Brillo
      if (i == currentIndex || touched[i]) {
        canvas.drawCircle(
          Offset(puntos[i].dx - 2, puntos[i].dy - 2),
          radius * (config.numeroLineas == 1 ? 0.4 : 0.3),
          Paint()..color = Colors.white.withOpacity(config.numeroLineas == 1 ? 0.6 : 0.7),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant LineaDiagonalPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex || oldDelegate.pulseValue != pulseValue;
  }
}