import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream/Stream/figuras.dart' as figuras;

// ============================================
// MAIN - PUNTO DE ENTRADA DE LA APP DE FIGURAS
// ============================================

class FigurasLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende a Trazar Figuras',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: 'level_selection_figuras',
      routes: {
// Rutas para el juego de Figuras
'level_selection_figuras': (context) => figuras.FigurasLevelSelectionScreen(),
'figura_circulo': (context) => figuras.FiguraActivity(figura: 'Circulo'),
'figura_cuadrado': (context) => figuras.FiguraActivity(figura: 'Cuadrado'),
'figura_triangulo': (context) => figuras.FiguraActivity(figura: 'Triangulo'),
'figura_rectangulo': (context) => figuras.FiguraActivity(figura: 'Rectangulo'),
'figura_estrella': (context) => figuras.FiguraActivity(figura: 'Estrella'),
'figura_onda': (context) => figuras.FiguraActivity(figura: 'Onda'),
'figura_espiral': (context) => figuras.FiguraActivity(figura: 'Espiral'),
'figura_rectaespiral': (context) => figuras.FiguraActivity(figura: 'Recta Espiral'),
'figura_escalonadas': (context) => figuras.FiguraActivity(figura: 'Escalonadas'),
      },
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN DE NIVELES DE FIGURAS
// ============================================
class FigurasLevelSelectionScreen extends StatefulWidget {
  @override
  _FigurasLevelSelectionScreenState createState() =>
      _FigurasLevelSelectionScreenState();
}

class _FigurasLevelSelectionScreenState
    extends State<FigurasLevelSelectionScreen> {
  Set<String> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  final List<String> figuras = [
    'Circulo', 'Cuadrado', 'Triangulo', 'Rectangulo', 'Estrella',
    'Onda', 'Espiral', 'Recta Espiral', 'Escalonadas'
  ];
  final int totalLevels = 9;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      completedLevels =
          (prefs.getStringList('completed_figuras') ?? []).toSet();

      if (completedLevels.isEmpty) {
        currentLevel = 0;
      } else {
        for (int i = 0; i < totalLevels; i++) {
          if (!completedLevels.contains(_getFiguraId(figuras[i]))) {
            currentLevel = i;
            break;
          }
        }
        if (completedLevels.length >= totalLevels) {
          currentLevel = totalLevels -1;
        }
      }
      isLoading = false;
    });
  }

  String _getFiguraId(String figuraName) {
    return 'figura_${figuraName.toLowerCase().replaceAll(' ', '_')}';
  }

  BoxDecoration getLevelDecoration(int levelId) {
    final isActive = levelId == currentLevel;
    final isCompleted = completedLevels.contains(_getFiguraId(figuras[levelId]));
    final isLocked = levelId > currentLevel;

    Color lockedColor = Colors.grey[300]!;
    List<Color> activeGradient = [Color(0xFFFBBF24), Color(0xFFF59E0B)];
    List<Color> completedGradient = [Color(0xFF10B981), Color(0xFF059669)];
    List<Color> defaultGradient = [Color(0xFFEC4899), Color(0xFFDB2777)];

    List<BoxShadow> defaultShadow = const [
      BoxShadow(
          color: Color(0xFFC4C6CA),
          offset: Offset(8, 8),
          blurRadius: 16),
      BoxShadow(
          color: Colors.white,
          offset: Offset(-8, -8),
          blurRadius: 16),
    ];

    if (isLocked) {
      return BoxDecoration(
        color: lockedColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: defaultShadow,
      );
    }

    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isActive
            ? activeGradient
            : isCompleted
                ? completedGradient
                : defaultGradient,
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: defaultShadow,
    );
  }

  void handleLevelClick(int levelId) {
    if (levelId <= currentLevel) {
      HapticFeedback.mediumImpact();
      Navigator.pushNamed(context, _getFiguraId(figuras[levelId])).then((_) {
        _loadProgress();
      });
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Completa la figura ${figuras[levelId - 1]} primero!'),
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
      appBar: AppBar(
        title: Text('Trazado de Figuras'),
        centerTitle: true,
        backgroundColor: Color(0xFFEC4899),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0xFFC4C6CA),
                        offset: Offset(12, 12),
                        blurRadius: 24),
                    BoxShadow(
                        color: Colors.white,
                        offset: Offset(-12, -12),
                        blurRadius: 24),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.emoji_events, color: Color(0xFF6B7280)),
                    const SizedBox(width: 8),
                    Text(
                      'Figura Actual: ${figuras[currentLevel]}',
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
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0xFFC4C6CA),
                        offset: Offset(8, 8),
                        blurRadius: 16),
                    BoxShadow(
                        color: Colors.white,
                        offset: Offset(-8, -8),
                        blurRadius: 16),
                  ],
                ),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: List.generate(totalLevels, (index) {
                    final levelId = index;
                    final isLocked = levelId > currentLevel;
                    final isCompleted =
                        completedLevels.contains(_getFiguraId(figuras[levelId]));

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
                                      figuras[levelId].substring(0,1),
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
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================
// LEVEL MANAGER CON PERSISTENCIA PARA FIGURAS
// ============================================
class FiguraLevelManager {
  static Future<void> completeActivity(String activityName) async {
    print('✅ Actividad de figura completada: $activityName');
    final prefs = await SharedPreferences.getInstance();

    List<String> completed = prefs.getStringList('completed_figuras') ?? [];
    if (!completed.contains(activityName)) {
      completed.add(activityName);
      await prefs.setStringList('completed_figuras', completed);
    }

    // ⭐ AGREGAR ESTA VERIFICACIÓN ⭐
    // Si se completaron las 9 figuras, marcar el nivel como completado
    if (completed.length >= 9) {
      await prefs.setBool('figuras_completed', true);
      print('🎉 ¡Nivel de Figuras COMPLETADO!');
    }
  }

  static Future<String?> getNextActivity(String currentFigura) async {
    final figuras = [
      'figura_circulo', 'figura_cuadrado', 'figura_triangulo', 'figura_rectangulo', 'figura_estrella',
      'figura_onda', 'figura_espiral', 'figura_recta_espiral', 'figura_escalonadas'
    ];
    final currentIndex = figuras.indexOf(currentFigura);
    
    if (currentIndex != -1 && currentIndex < figuras.length - 1) {
      return figuras[currentIndex + 1];
    }
    return null;
  }
}

// ============================================
// CONFIGURACIÓN DE FIGURAS
// ============================================
class FiguraConfig {
  final String figura;
  final int totalPoints;
  final List<Color> gradientColors;
  final List<Offset> Function(Size size) calculatePoints;
  final void Function(Canvas canvas, Size size, Paint guidePaint) drawGuide;

  FiguraConfig({
    required this.figura,
    required this.totalPoints,
    required this.gradientColors,
    required this.calculatePoints,
    required this.drawGuide,
  });

  static final Map<String, FiguraConfig> configs = {
    'Circulo': FiguraConfig(
      figura: 'Circulo',
      totalPoints: 33,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      calculatePoints: _calculateCirculoPoints,
      drawGuide: _drawGuideCirculo,
    ),
    'Cuadrado': FiguraConfig(
      figura: 'Cuadrado',
      totalPoints: 44,
      gradientColors: [Colors.orange[200]!, Colors.red[100]!],
      calculatePoints: _calculateCuadradoPoints,
      drawGuide: _drawGuideCuadrado,
    ),
    'Triangulo': FiguraConfig(
      figura: 'Triangulo',
      totalPoints: 33,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!],
      calculatePoints: _calculateTrianguloPoints,
      drawGuide: _drawGuideTriangulo,
    ),
    'Rectangulo': FiguraConfig(
      figura: 'Rectangulo',
      totalPoints: 40,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!],
      calculatePoints: _calculateRectanguloPoints,
      drawGuide: _drawGuideRectangulo,
    ),
    'Estrella': FiguraConfig(
      figura: 'Estrella',
      totalPoints: 10,
      gradientColors: [Colors.indigo[200]!, Colors.purple[100]!],
      calculatePoints: _calculateEstrellaPoints,
      drawGuide: _drawGuideEstrella,
    ),
    'Onda': FiguraConfig(
      figura: 'Onda',
      totalPoints: 36,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!],
      calculatePoints: _calculateOndaPoints,
      drawGuide: _drawGuideOnda,
    ),
    'Espiral': FiguraConfig(
      figura: 'Espiral',
      totalPoints: 60,
      gradientColors: [Colors.teal[200]!, Colors.cyan[100]!],
      calculatePoints: _calculateEspiralPoints,
      drawGuide: _drawGuideEspiral,
    ),
    'Recta Espiral': FiguraConfig(
      figura: 'Recta Espiral',
      totalPoints: 64,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!],
      calculatePoints: _calculateRectaEspiralPoints,
      drawGuide: _drawGuideRectaEspiral,
    ),
    'Escalonadas': FiguraConfig(
      figura: 'Escalonadas',
      totalPoints: 36,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!],
      calculatePoints: _calculateEscalonadasPoints,
      drawGuide: _drawGuideEscalonadas,
    ),
  };

  // --- Círculo (copiado de circulo.dart) ---
  static List<Offset> _calculateCirculoPoints(Size size) {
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
  static void _drawGuideCirculo(Canvas canvas, Size size, Paint guidePaint) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 110.0;
    canvas.drawCircle(center, radius, guidePaint);
  }

  // --- Cuadrado (copiado de cuadrado.dart) ---
  static List<Offset> _calculateCuadradoPoints(Size size) {
    List<Offset> points = [];
    final topLeft = Offset(50, 50);
    final topRight = Offset(250, 50);
    final bottomRight = Offset(250, 250);
    final bottomLeft = Offset(50, 250);

    final sides = [
      [topLeft, topRight],
      [topRight, bottomRight],
      [bottomRight, bottomLeft],
      [bottomLeft, topLeft],
    ];

    const pointsPerSide = 11;
    for (final side in sides) {
      final start = side[0];
      final end = side[1];
      for (int i = 0; i < pointsPerSide; i++) {
        final t = (i + 1) / (pointsPerSide + 1);
        final x = start.dx + t * (end.dx - start.dx);
        final y = start.dy + t * (end.dy - start.dy);
        points.add(Offset(x, y));
      }
    }
    return points;
  }
  static void _drawGuideCuadrado(Canvas canvas, Size size, Paint guidePaint) {
    final rect = Rect.fromLTRB(50, 50, 250, 250);
    canvas.drawRect(rect, guidePaint);
  }

  // --- Triángulo (copiado de triangulo.dart) ---
  static List<Offset> _calculateTrianguloPoints(Size size) {
    List<Offset> points = [];
    final top = Offset(150, 60);
    final bottomLeft = Offset(60, 240);
    final bottomRight = Offset(240, 240);
    
    final sides = [
      [top, bottomLeft],
      [bottomLeft, bottomRight],
      [bottomRight, top],
    ];

    const pointsPerSide = 11;
    for (final side in sides) {
      final start = side[0];
      final end = side[1];
      for (int i = 0; i < pointsPerSide; i++) {
        final t = (i + 1) / (pointsPerSide + 1);
        final x = start.dx + t * (end.dx - start.dx);
        final y = start.dy + t * (end.dy - start.dy);
        points.add(Offset(x, y));
      }
    }
    return points;
  }
  static void _drawGuideTriangulo(Canvas canvas, Size size, Paint guidePaint) {
    final top = Offset(150, 60);
    final bottomLeft = Offset(60, 240);
    final bottomRight = Offset(240, 240);
    
    final path = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..close();

    canvas.drawPath(path, guidePaint);
  }

  // --- Rectángulo (copiado de rectangulo.dart) ---
  static List<Offset> _calculateRectanguloPoints(Size size) {
    List<Offset> puntos = [];
    final centro = Offset(150, 150);
    final tamanoRectangulo = Size(280, 200);
    final mitades = Offset(tamanoRectangulo.width / 2, tamanoRectangulo.height / 2);
    
    final lados = [
      [Offset(-mitades.dx, -mitades.dy), Offset(mitades.dx, -mitades.dy)],
      [Offset(mitades.dx, -mitades.dy), Offset(mitades.dx, mitades.dy)],
      [Offset(mitades.dx, mitades.dy), Offset(-mitades.dx, mitades.dy)],
      [Offset(-mitades.dx, mitades.dy), Offset(-mitades.dx, -mitades.dy)],
    ];

    for (final lado in lados) {
      final inicio = lado[0];
      final fin = lado[1];
      for (int i = 0; i < 10; i++) {
        final t = (i + 1) / 11;
        final puntoRelativo = Offset(
          inicio.dx + t * (fin.dx - inicio.dx),
          inicio.dy + t * (fin.dy - inicio.dy)
        );
        puntos.add(puntoRelativo + centro);
      }
    }
    return puntos;
  }
  static void _drawGuideRectangulo(Canvas canvas, Size size, Paint guidePaint) {
    final centro = size.center(Offset.zero);
    final tamano = Size(280, 200);
    final rect = Rect.fromCenter(
      center: centro,
      width: tamano.width,
      height: tamano.height
    );
    canvas.drawRect(rect, guidePaint);
  }

  // --- Estrella (copiado de estrella.dart) ---
  static List<Offset> _calculateEstrellaPoints(Size size) {
    List<Offset> calculatedPoints = [];
    double radius = 120.0;
    double centerX = 150.0;
    double centerY = 150.0;
    for (int i = 0; i < 10; i++) {
      double angle = (i * pi / 5) - (pi / 2);
      double r = (i % 2 == 0) ? radius : radius / 2;
      double x = centerX + r * cos(angle);
      double y = centerY + r * sin(angle);
      calculatedPoints.add(Offset(x, y));
    }
    return calculatedPoints;
  }
  static void _drawGuideEstrella(Canvas canvas, Size size, Paint guidePaint) {
    double radius = 120.0;
    double centerX = 150.0;
    double centerY = 150.0;
    
    final path = Path();
    for (int i = 0; i < 10; i++) {
      double angle = (i * pi / 5) - (pi / 2);
      double r = (i % 2 == 0) ? radius : radius / 2;
      double x = centerX + r * cos(angle);
      double y = centerY + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, guidePaint);
  }

  // --- Onda (copiado de onda.dart) ---
  static List<Offset> _calculateOndaPoints(Size size) {
    List<Offset> puntos = [];
    const double longitud = 700;
    const double inicioX = 50;
    const double separacionPuntos = 20;
    const double amplitud = 40;
    const int numOndas = 4;

    for (double x = inicioX; x <= inicioX + longitud; x += separacionPuntos) {
      double y = 200 + amplitud * sin((x - inicioX) * (2 * pi * numOndas) / longitud);
      puntos.add(Offset(x, y));
    }
    return puntos;
  }
  static void _drawGuideOnda(Canvas canvas, Size size, Paint guidePaint) {
    const double longitud = 700;
    const double inicioX = 50;
    const double amplitud = 40;
    const int numOndas = 4;
    
    final path = Path();
    path.moveTo(inicioX, 200);
    for (int i = 1; i < 100; i++) {
      double x = inicioX + longitud * i / 99;
      double y = 200 + amplitud * sin((x - inicioX) * (2 * pi * numOndas) / longitud);
      path.lineTo(x, y);
    }
    canvas.drawPath(path, guidePaint);
  }

  // --- Espiral (copiado de espiral.dart) ---
  static List<Offset> _calculateEspiralPoints(Size size) {
    List<Offset> puntos = [];
    final centro = Offset(150, 150);
    double radio = 15.0;
    double angulo = 0.0;
    const double incrementoAngulo = 0.3;
    const double densidadEspiral = 3;
    const int vueltas = 4;

    for (int i = 0; i < 60; i++) {
      final x = radio * cos(angulo);
      final y = radio * sin(angulo);
      
      puntos.add(Offset(x, y) + centro);
      
      radio += densidadEspiral;
      angulo += incrementoAngulo;
      
      if (angulo > vueltas * 2 * pi) break;
    }
    return puntos;
  }
  static void _drawGuideEspiral(Canvas canvas, Size size, Paint guidePaint) {
    final centro = Offset(150, 150);
    double radio = 15.0;
    double angulo = 0.0;
    const double incrementoAngulo = 0.3;
    const double densidadEspiral = 3;
    const int vueltas = 4;
    
    final path = Path();
    path.moveTo(centro.dx, centro.dy);
    
    for (int i = 0; i < 200; i++) {
      final x = radio * cos(angulo);
      final y = radio * sin(angulo);
      path.lineTo(centro.dx + x, centro.dy + y);
      radio += densidadEspiral / 3;
      angulo += incrementoAngulo / 3;
      if (angulo > vueltas * 2 * pi) break;
    }
    canvas.drawPath(path, guidePaint);
  }

  // --- Recta Espiral (copiado de rectaespiral.dart) ---
  static List<Offset> _calculateRectaEspiralPoints(Size size) {
    List<Offset> puntos = [];
    const int filas = 8;
    const int columnas = 8;
    const double tamanoCelda = 35;
    
    double anchoTotal = (columnas - 1) * tamanoCelda;
    double altoTotal = (filas - 1) * tamanoCelda;
    
    double offsetX = (400 - anchoTotal) / 2;
    double offsetY = (400 - altoTotal) / 2;
    
    int inicioFila = 0, finFila = filas - 1;
    int inicioCol = 0, finCol = columnas - 1;
    
    while (inicioFila <= finFila && inicioCol <= finCol) {
      for (int i = inicioCol; i <= finCol; i++) {
        puntos.add(Offset(i * tamanoCelda + offsetX, inicioFila * tamanoCelda + offsetY));
      }
      inicioFila++;
      
      for (int i = inicioFila; i <= finFila; i++) {
        puntos.add(Offset(finCol * tamanoCelda + offsetX, i * tamanoCelda + offsetY));
      }
      finCol--;
      
      if (inicioFila <= finFila) {
        for (int i = finCol; i >= inicioCol; i--) {
          puntos.add(Offset(i * tamanoCelda + offsetX, finFila * tamanoCelda + offsetY));
        }
        finFila--;
      }
      
      if (inicioCol <= finCol) {
        for (int i = finFila; i >= inicioFila; i--) {
          puntos.add(Offset(inicioCol * tamanoCelda + offsetX, i * tamanoCelda + offsetY));
        }
        inicioCol++;
      }
    }
    return puntos;
  }
  static void _drawGuideRectaEspiral(Canvas canvas, Size size, Paint guidePaint) {
    final puntos = _calculateRectaEspiralPoints(size);
    if (puntos.isEmpty) return;
    
    final path = Path();
    path.moveTo(puntos.first.dx, puntos.first.dy);
    for (var punto in puntos.skip(1)) {
      path.lineTo(punto.dx, punto.dy);
    }
    canvas.drawPath(path, guidePaint);
  }

  // --- Escalonadas (copiado de escalonadas.dart) ---
  static List<Offset> _calculateEscalonadasPoints(Size size) {
    List<Offset> puntos1 = [];
    const double inicioX = 140;
    const double inicioY = 150;
    const double lado = 50;
    const int numEscalones = 3;
    
    double x1 = inicioX;
    double y = inicioY;
    bool horizontal = true;
    
    for (int i = 0; i < numEscalones * 2; i++) {
      for (int j = 0; j < 3; j++) {
        puntos1.add(Offset(x1, y));
        if (horizontal) {
          x1 += lado / 2;
        } else {
          y += lado / 2;
        }
      }
      horizontal = !horizontal;
    }
    return puntos1;
  }
  static void _drawGuideEscalonadas(Canvas canvas, Size size, Paint guidePaint) {
    final puntos = _calculateEscalonadasPoints(size);
    if (puntos.isEmpty) return;
    
    final path = Path();
    path.moveTo(puntos.first.dx, puntos.first.dy);
    for (var p in puntos.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, guidePaint);
  }
}

// ============================================
// CLASE PRINCIPAL DE LA ACTIVIDAD DE FIGURAS
// ============================================
class FiguraActivity extends StatelessWidget {
  final String figura;

  const FiguraActivity({Key? key, required this.figura}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = FiguraConfig.configs[figura];
    if (config == null) {
      return Scaffold(
        body: Center(
          child: Text('Figura $figura no configurada'),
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
                child: FiguraPoints(config: config),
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
            child: Icon(Icons.arrow_back, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}

class FiguraPoints extends StatefulWidget {
  final FiguraConfig config;

  const FiguraPoints({Key? key, required this.config}) : super(key: key);

  @override
  FiguraPointsState createState() => FiguraPointsState();
}

class FiguraPointsState extends State<FiguraPoints>
    with TickerProviderStateMixin {
  late List<bool> touched;
  late ConfettiController _confettiController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final AudioPlayer _audioPlayer =
      AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  bool _activityCompleted = false;
  int currentIndex = 0;
  bool isSequential = false;

  final List<Color> pointColors = [
    Colors.red, Colors.blue, Colors.green, Colors.yellow,
    Colors.orange, Colors.purple, Colors.pink,
  ];

  @override
  void initState() {
    super.initState();
    touched = List.generate(widget.config.totalPoints, (index) => false);
    
    // Determinar si la figura requiere trazado secuencial
    isSequential = ['Onda', 'Espiral', 'Recta Espiral', 'Escalonadas'].contains(widget.config.figura);

    _confettiController = ConfettiController(duration: Duration(seconds: 3));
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
      String figuraId = 'figura_${widget.config.figura.toLowerCase().replaceAll(' ', '_')}';
      FiguraLevelManager.completeActivity(figuraId);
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
          style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.blue[700]),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: Colors.amber, size: 80),
            SizedBox(height: 15),
            Text(
              '¡Has completado la figura ${widget.config.figura} perfectamente!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              String figuraId = 'figura_${widget.config.figura.toLowerCase().replaceAll(' ', '_')}';
              final nextActivity =
                  await FiguraLevelManager.getNextActivity(figuraId);
              if (nextActivity != null) {
                Navigator.of(context).pushReplacementNamed(nextActivity);
              } else {
                Navigator.of(context).pop();
              }
            },
            child: Text('Siguiente',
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

  void _handleTouch(Offset position) {
    List<Offset> points = widget.config.calculatePoints(Size(300, 300));

    for (int i = 0; i < points.length; i++) {
      // Si es secuencial, solo permitir tocar el punto actual
      if (isSequential && i != currentIndex) continue;
      
      if ((position - points[i]).distance < 30 && !touched[i]) {
        setState(() {
          touched[i] = true;
          if (isSequential) currentIndex++;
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
                    painter: FiguraPainter(
                      touched: touched,
                      colors: pointColors,
                      config: widget.config,
                      currentIndex: currentIndex,
                      isSequential: isSequential,
                      pulseValue: _pulseAnimation.value,
                    ),
                  ),
                  onPanStart: (details) {
                    final RenderBox renderBox =
                        context.findRenderObject() as RenderBox;
                    _handleTouch(
                        renderBox.globalToLocal(details.globalPosition));
                  },
                  onPanUpdate: (details) {
                    final RenderBox renderBox =
                        context.findRenderObject() as RenderBox;
                    _handleTouch(
                        renderBox.globalToLocal(details.globalPosition));
                  },
                  onTapDown: (details) {
                    final RenderBox renderBox =
                        context.findRenderObject() as RenderBox;
                    _handleTouch(
                        renderBox.globalToLocal(details.globalPosition));
                  },
                ),
              );
            }),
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

class FiguraPainter extends CustomPainter {
  final List<bool> touched;
  final List<Color> colors;
  final FiguraConfig config;
  final int currentIndex;
  final bool isSequential;
  final double pulseValue;

  FiguraPainter({
    required this.touched,
    required this.colors,
    required this.config,
    required this.currentIndex,
    required this.isSequential,
    required this.pulseValue,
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

    // Dibujar progreso completado para figuras secuenciales
    if (isSequential && currentIndex > 1) {
      final pathCompleted = Path();
      pathCompleted.moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < currentIndex; i++) {
        pathCompleted.lineTo(points[i].dx, points[i].dy);
      }

      final pinturaCompletado = Paint()
        ..shader = LinearGradient(
          colors: [colors[0], colors[2]],
        ).createShader(Rect.fromPoints(points.first, points[currentIndex - 1]))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(pathCompleted, pinturaCompletado);
    }

    for (int i = 0; i < points.length; i++) {
      final shadowPaint = Paint()
        ..color = Colors.black26
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
      
      double pointSize = touched[i] ? 18 : 14;
      if (isSequential && i == currentIndex) {
        pointSize = 14 * pulseValue;
      }
      
      canvas.drawCircle(Offset(points[i].dx + 2, points[i].dy + 2),
          pointSize, shadowPaint);

      Color pointColor;
      if (touched[i]) {
        pointColor = colors[i % colors.length];
      } else if (isSequential && i == currentIndex) {
        pointColor = Colors.amber;
      } else {
        pointColor = Colors.grey[350]!;
      }

      canvas.drawCircle(
          points[i],
          pointSize - 1,
          Paint()..color = pointColor);

      if (touched[i] || (isSequential && i == currentIndex)) {
        canvas.drawCircle(Offset(points[i].dx - 4, points[i].dy - 4), 6,
            Paint()..color = Colors.white.withOpacity(0.6));
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}