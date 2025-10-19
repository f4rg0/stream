import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        'level_selection_figuras': (context) => FigurasLevelSelectionScreen(),
        'figura_1': (context) => FiguraActivity(figura: 'Circulo'),
        'figura_2': (context) => FiguraActivity(figura: 'Triangulo'),
        'figura_3': (context) => FiguraActivity(figura: 'Cuadrado'),
        'figura_4': (context) => FiguraActivity(figura: 'Rectangulo'),
        'figura_5': (context) => FiguraActivity(figura: 'Estrella'),
        'figura_6': (context) => FiguraActivity(figura: 'Espiral'),
        'figura_7': (context) => FiguraActivity(figura: 'Espiral Cuadrada'),
        'figura_8': (context) => FiguraActivity(figura: 'Corazon'),
        'figura_9': (context) => FiguraActivity(figura: 'Hexagono'),
        'figura_10': (context) => FiguraActivity(figura: 'Rombo'),
        'figura_11': (context) => FiguraActivity(figura: 'Pentagono'),
        'figura_12': (context) => FiguraActivity(figura: 'Ovalo'),
        'figura_13': (context) => FiguraActivity(figura: 'Circulo2'),
        'figura_14': (context) => FiguraActivity(figura: 'Triangulo2'),
        'figura_15': (context) => FiguraActivity(figura: 'Cuadrado2'),
        'figura_16': (context) => FiguraActivity(figura: 'Rectangulo2'),
        'figura_17': (context) => FiguraActivity(figura: 'Estrella2'),
        'figura_18': (context) => FiguraActivity(figura: 'Espiral2'),
        'figura_19': (context) => FiguraActivity(figura: 'Espiral Cuadrada2'),
        'figura_20': (context) => FiguraActivity(figura: 'Onda'),
        'figura_21': (context) => FiguraActivity(figura: 'Escalonada'),
      },
    );
  }
}

// ============================================
// PANTALLA DE SELECCIÓN DE NIVELES DE FIGURAS
// ============================================
class FigurasLevelSelectionScreen extends StatefulWidget {
  const FigurasLevelSelectionScreen({super.key});

  @override
  _FigurasLevelSelectionScreenState createState() =>
      _FigurasLevelSelectionScreenState();
}

class _FigurasLevelSelectionScreenState
    extends State<FigurasLevelSelectionScreen> with TickerProviderStateMixin {
  Set<String> completedLevels = {};
  bool isLoading = true;
  int currentLevel = 0;
  late AnimationController _bounceController;

  final List<LevelData> levels = [
    LevelData(
      title: 'Círculo',
      subtitle: 'Básico',
      icon: Icons.circle,
      color: Color(0xFF58CC02),
      route: 'figura_1',
      levelId: 'circulo',
    ),
    LevelData(
      title: 'Triángulo',
      subtitle: 'Básico',
      icon: Icons.change_history,
      color: Color(0xFF1CB0F6),
      route: 'figura_2',
      levelId: 'triangulo',
    ),
    LevelData(
      title: 'Cuadrado',
      subtitle: 'Intermedio',
      icon: Icons.crop_square,
      color: Color(0xFFFF9600),
      route: 'figura_3',
      levelId: 'cuadrado',
    ),
    LevelData(
      title: 'Rectángulo',
      subtitle: 'Intermedio',
      icon: Icons.rectangle,
      color: Color(0xFFCE82FF),
      route: 'figura_4',
      levelId: 'rectangulo',
    ),
    LevelData(
      title: 'Estrella',
      subtitle: 'Avanzado',
      icon: Icons.star,
      color: Color(0xFFFFD700),
      route: 'figura_5',
      levelId: 'estrella',
    ),
    LevelData(
      title: 'Espiral',
      subtitle: 'Avanzado',
      icon: Icons.rotate_right,
      color: Color(0xFF00D4AA),
      route: 'figura_6',
      levelId: 'espiral',
    ),
    LevelData(
      title: 'Espiral Cuadrada',
      subtitle: 'Experto',
      icon: Icons.square_foot,
      color: Color(0xFFFF3860),
      route: 'figura_7',
      levelId: 'espiral_cuadrada',
    ),
    LevelData(
      title: 'Corazón',
      subtitle: 'Experto',
      icon: Icons.favorite,
      color: Color(0xFFFF1493),
      route: 'figura_8',
      levelId: 'corazon',
    ),
    LevelData(
      title: 'Hexágono',
      subtitle: 'Maestro',
      icon: Icons.hexagon,
      color: Color(0xFF7B68EE),
      route: 'figura_9',
      levelId: 'hexagono',
    ),
    LevelData(
      title: 'Rombo',
      subtitle: 'Maestro',
      icon: Icons.diamond,
      color: Color(0xFF00BFFF),
      route: 'figura_10',
      levelId: 'rombo',
    ),
    LevelData(
      title: 'Pentágono',
      subtitle: 'Genio',
      icon: Icons.pentagon,
      color: Color(0xFF32CD32),
      route: 'figura_11',
      levelId: 'pentagono',
    ),
    LevelData(
      title: 'Óvalo',
      subtitle: 'Genio',
      icon: Icons.egg,
      color: Color(0xFFFF8C00),
      route: 'figura_12',
      levelId: 'ovalo',
    ),
    LevelData(
      title: 'Círculo 2',
      subtitle: 'Básico Plus',
      icon: Icons.circle_outlined,
      color: Color(0xFF4CAF50),
      route: 'figura_13',
      levelId: 'circulo2',
    ),
    LevelData(
      title: 'Triángulo 2',
      subtitle: 'Básico Plus',
      icon: Icons.change_history_outlined,
      color: Color(0xFF2196F3),
      route: 'figura_14',
      levelId: 'triangulo2',
    ),
    LevelData(
      title: 'Cuadrado 2',
      subtitle: 'Intermedio Plus',
      icon: Icons.crop_square_outlined,
      color: Color(0xFFFF9800),
      route: 'figura_15',
      levelId: 'cuadrado2',
    ),
    LevelData(
      title: 'Rectángulo 2',
      subtitle: 'Intermedio Plus',
      icon: Icons.rectangle_outlined,
      color: Color(0xFF9C27B0),
      route: 'figura_16',
      levelId: 'rectangulo2',
    ),
    LevelData(
      title: 'Estrella 2',
      subtitle: 'Avanzado Plus',
      icon: Icons.star_border,
      color: Color(0xFFFFC107),
      route: 'figura_17',
      levelId: 'estrella2',
    ),
    LevelData(
      title: 'Espiral 2',
      subtitle: 'Avanzado Plus',
      icon: Icons.rotate_left,
      color: Color(0xFF009688),
      route: 'figura_18',
      levelId: 'espiral2',
    ),
    LevelData(
      title: 'Espiral Cuadrada 2',
      subtitle: 'Experto Plus',
      icon: Icons.square_outlined,
      color: Color(0xFFE91E63),
      route: 'figura_19',
      levelId: 'espiral_cuadrada2',
    ),
    LevelData(
      title: 'Onda',
      subtitle: 'Maestro Plus',
      icon: Icons.waves,
      color: Color(0xFF3F51B5),
      route: 'figura_20',
      levelId: 'onda',
    ),
    LevelData(
      title: 'Escalonada',
      subtitle: 'Genio Plus',
      icon: Icons.stairs,
      color: Color(0xFF673AB7),
      route: 'figura_21',
      levelId: 'escalonada',
    ),
  ];

  final int totalLevels = 21;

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
      completedLevels = (prefs.getStringList('completed_figuras') ?? []).toSet();

      // CORRECCIÓN: Encontrar el primer nivel NO completado
      currentLevel = totalLevels; // Inicializar con el último nivel
      
      for (int i = 0; i < totalLevels; i++) {
        if (!completedLevels.contains(levels[i].levelId)) {
          currentLevel = i;
          break;
        }
      }
      
      // Si todos están completados, currentLevel será el último índice
      if (completedLevels.length == totalLevels) {
        currentLevel = totalLevels - 1;
      }

      // DEBUG: Verificar el progreso
      print('🔍 DEBUG Figuras:');
      print('  Niveles completados: ${completedLevels.length}/$totalLevels');
      print('  Current Level: $currentLevel');
      print('  Niveles: ${completedLevels.toList()}');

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
        backgroundColor: Color(0xFFFF9600),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFFFF9600),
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
                  'Trazado de Figuras',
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
                backgroundColor: Color(0xFFFF9600),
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
// LEVEL MANAGER CON PERSISTENCIA PARA FIGURAS - CORREGIDO
// ============================================
class FiguraLevelManager {
  static Future<void> completeActivity(String activityName) async {
    print('✅ Figura completada: $activityName');
    final prefs = await SharedPreferences.getInstance();

    List<String> completed = prefs.getStringList('completed_figuras') ?? [];
    
    // Convertir el nombre de la actividad al formato correcto
    String formattedName = _formatActivityName(activityName);
    
    if (!completed.contains(formattedName)) {
      completed.add(formattedName);
      await prefs.setStringList('completed_figuras', completed);
      
      // DEBUG: Verificar que se guardó correctamente
      print('📁 Guardado en SharedPreferences: $completed');
    }
  }

  static Future<String?> getNextActivity(String currentFigura) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> completed = prefs.getStringList('completed_figuras') ?? [];
    
    // Lista completa y ordenada de todas las figuras
    final figuras = [
      'circulo',        // figura_1
      'triangulo',      // figura_2  
      'cuadrado',       // figura_3
      'rectangulo',     // figura_4
      'estrella',       // figura_5
      'espiral',        // figura_6
      'espiral_cuadrada', // figura_7
      'corazon',        // figura_8
      'hexagono',       // figura_9
      'rombo',          // figura_10
      'pentagono',      // figura_11
      'ovalo',          // figura_12
      'circulo2',       // figura_13
      'triangulo2',     // figura_14
      'cuadrado2',      // figura_15
      'rectangulo2',    // figura_16
      'estrella2',      // figura_17
      'espiral2',       // figura_18
      'espiral_cuadrada2', // figura_19
      'onda',           // figura_20
      'escalonada',     // figura_21
    ];

    // Convertir el nombre actual al formato estandarizado
    String currentId = _formatActivityName(currentFigura);
    print('🔍 Buscando siguiente figura para: $currentId');
    
    // Encontrar el índice actual
    int currentIndex = figuras.indexOf(currentId);
    print('📊 Índice actual: $currentIndex');
    
    if (currentIndex == -1) {
      print('❌ No se encontró la figura actual en la lista');
      return null;
    }
    
    // Buscar la siguiente figura no completada
    for (int i = currentIndex + 1; i < figuras.length; i++) {
      String nextFigura = figuras[i];
      String routeName = _getRouteName(nextFigura);
      
      print('🔎 Verificando figura: $nextFigura -> $routeName');
      
      // Si no está completada, esta es la siguiente
      if (!completed.contains(nextFigura)) {
        print('🎯 Siguiente figura encontrada: $routeName');
        return routeName;
      }
    }
    
    // Si llegamos aquí, no hay más figuras por completar
    print('✅ Todas las figuras están completadas');
    return null;
  }

  // Helper para formatear nombres de actividad
  static String _formatActivityName(String activityName) {
    // Convertir a minúsculas y reemplazar espacios con underscores
    return activityName.toLowerCase().replaceAll(' ', '_');
  }

  // Helper para obtener el nombre de la ruta desde el nombre de la figura
  static String _getRouteName(String figuraName) {
    // Mapeo de nombres de figura a rutas
    final Map<String, String> routeMap = {
      'circulo': 'figura_1',
      'triangulo': 'figura_2',
      'cuadrado': 'figura_3',
      'rectangulo': 'figura_4',
      'estrella': 'figura_5',
      'espiral': 'figura_6',
      'espiral_cuadrada': 'figura_7',
      'corazon': 'figura_8',
      'hexagono': 'figura_9',
      'rombo': 'figura_10',
      'pentagono': 'figura_11',
      'ovalo': 'figura_12',
      'circulo2': 'figura_13',
      'triangulo2': 'figura_14',
      'cuadrado2': 'figura_15',
      'rectangulo2': 'figura_16',
      'estrella2': 'figura_17',
      'espiral2': 'figura_18',
      'espiral_cuadrada2': 'figura_19',
      'onda': 'figura_20',
      'escalonada': 'figura_21',
    };
    
    return routeMap[figuraName] ?? 'figura_1'; // fallback por seguridad
  }
}

// ============================================
// CONFIGURACIÓN DE FIGURAS
// ============================================
class FiguraConfig {
  final String figura;
  final int puntosTotales;
  final List<Color> gradientColors;
  final List<Color> figuraColors;
  final double tamano;
  final TipoFigura tipo;

  FiguraConfig({
    required this.figura,
    required this.puntosTotales,
    required this.gradientColors,
    required this.figuraColors,
    required this.tamano,
    required this.tipo,
  });

  static final Map<String, FiguraConfig> configs = {
    'Circulo': FiguraConfig(
      figura: 'Circulo',
      puntosTotales: 24,
      gradientColors: [Colors.lightBlue[200]!, Colors.greenAccent[100]!],
      figuraColors: [Colors.red, Colors.blue, Colors.green],
      tamano: 200.0,
      tipo: TipoFigura.circulo,
    ),
    'Circulo2': FiguraConfig(
      figura: 'Circulo2',
      puntosTotales: 33,
      gradientColors: [Colors.blue[200]!, Colors.purple[100]!],
      figuraColors: [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.orange, Colors.purple, Colors.pink],
      tamano: 220.0,
      tipo: TipoFigura.circulo2,
    ),
    'Triangulo': FiguraConfig(
      figura: 'Triangulo',
      puntosTotales: 18,
      gradientColors: [Colors.orange[200]!, Colors.yellowAccent[100]!],
      figuraColors: [Colors.blue, Colors.lightBlue, Colors.cyan],
      tamano: 220.0,
      tipo: TipoFigura.triangulo,
    ),
    'Triangulo2': FiguraConfig(
      figura: 'Triangulo2',
      puntosTotales: 33,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!, Colors.blue[100]!, Colors.cyan[100]!, Colors.yellow[100]!],
      figuraColors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple],
      tamano: 240.0,
      tipo: TipoFigura.triangulo2,
    ),
    'Cuadrado': FiguraConfig(
      figura: 'Cuadrado',
      puntosTotales: 20,
      gradientColors: [Colors.purple[200]!, Colors.pinkAccent[100]!],
      figuraColors: [Colors.green, Colors.lightGreen, Colors.lime],
      tamano: 180.0,
      tipo: TipoFigura.cuadrado,
    ),
    'Cuadrado2': FiguraConfig(
      figura: 'Cuadrado2',
      puntosTotales: 44,
      gradientColors: [Colors.orange[200]!, Colors.red[100]!],
      figuraColors: [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.orange, Colors.purple, Colors.pink],
      tamano: 200.0,
      tipo: TipoFigura.cuadrado2,
    ),
    'Rectangulo': FiguraConfig(
      figura: 'Rectangulo',
      puntosTotales: 22,
      gradientColors: [Colors.indigo[200]!, Colors.purpleAccent[100]!],
      figuraColors: [Colors.orange, Colors.deepOrange, Colors.amber],
      tamano: 240.0,
      tipo: TipoFigura.rectangulo,
    ),
    'Rectangulo2': FiguraConfig(
      figura: 'Rectangulo2',
      puntosTotales: 40,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!, Colors.blue[100]!, Colors.cyan[100]!, Colors.yellow[100]!],
      figuraColors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple],
      tamano: 260.0,
      tipo: TipoFigura.rectangulo2,
    ),
    'Estrella': FiguraConfig(
      figura: 'Estrella',
      puntosTotales: 30,
      gradientColors: [Colors.yellow[200]!, Colors.orangeAccent[100]!],
      figuraColors: [Colors.yellow, Colors.amber, Colors.orange],
      tamano: 200.0,
      tipo: TipoFigura.estrella,
    ),
    'Estrella2': FiguraConfig(
      figura: 'Estrella2',
      puntosTotales: 10,
      gradientColors: [Colors.indigo[200]!, Colors.purple[100]!],
      figuraColors: [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.orange, Colors.purple, Colors.pink],
      tamano: 220.0,
      tipo: TipoFigura.estrella2,
    ),
    'Espiral': FiguraConfig(
      figura: 'Espiral',
      puntosTotales: 40,
      gradientColors: [Colors.teal[200]!, Colors.cyanAccent[100]!],
      figuraColors: [Colors.cyan, Colors.teal, Colors.blue],
      tamano: 180.0,
      tipo: TipoFigura.espiral,
    ),
    'Espiral2': FiguraConfig(
      figura: 'Espiral2',
      puntosTotales: 60,
      gradientColors: [Colors.teal[200]!, Colors.cyan[100]!],
      figuraColors: [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.orange, Colors.purple, Colors.pink],
      tamano: 190.0,
      tipo: TipoFigura.espiral2,
    ),
    'Espiral Cuadrada': FiguraConfig(
      figura: 'Espiral Cuadrada',
      puntosTotales: 45,
      gradientColors: [Colors.red[200]!, Colors.pinkAccent[100]!],
      figuraColors: [Colors.purple, Colors.deepPurple, Colors.indigo],
      tamano: 190.0,
      tipo: TipoFigura.espiralCuadrada,
    ),
    'Espiral Cuadrada2': FiguraConfig(
      figura: 'Espiral Cuadrada2',
      puntosTotales: 64,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!, Colors.blue[100]!, Colors.cyan[100]!, Colors.yellow[100]!],
      figuraColors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple],
      tamano: 200.0,
      tipo: TipoFigura.espiralCuadrada2,
    ),
    'Corazon': FiguraConfig(
      figura: 'Corazon',
      puntosTotales: 35,
      gradientColors: [Colors.pink[200]!, Colors.redAccent[100]!],
      figuraColors: [Colors.red, Colors.pink, Colors.purple],
      tamano: 210.0,
      tipo: TipoFigura.corazon,
    ),
    'Hexagono': FiguraConfig(
      figura: 'Hexagono',
      puntosTotales: 24,
      gradientColors: [Colors.blue[200]!, Colors.purpleAccent[100]!],
      figuraColors: [Colors.blue, Colors.indigo, Colors.purple],
      tamano: 200.0,
      tipo: TipoFigura.hexagono,
    ),
    'Rombo': FiguraConfig(
      figura: 'Rombo',
      puntosTotales: 20,
      gradientColors: [Colors.cyan[200]!, Colors.blueAccent[100]!],
      figuraColors: [Colors.cyan, Colors.lightBlue, Colors.blue],
      tamano: 190.0,
      tipo: TipoFigura.rombo,
    ),
    'Pentagono': FiguraConfig(
      figura: 'Pentagono',
      puntosTotales: 22,
      gradientColors: [Colors.green[200]!, Colors.lightGreenAccent[100]!],
      figuraColors: [Colors.green, Colors.lightGreen, Colors.lime],
      tamano: 200.0,
      tipo: TipoFigura.pentagono,
    ),
    'Ovalo': FiguraConfig(
      figura: 'Ovalo',
      puntosTotales: 28,
      gradientColors: [Colors.orange[200]!, Colors.amberAccent[100]!],
      figuraColors: [Colors.orange, Colors.deepOrange, Colors.red],
      tamano: 220.0,
      tipo: TipoFigura.ovalo,
    ),
    'Onda': FiguraConfig(
      figura: 'Onda',
      puntosTotales: 36,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!, Colors.blue[100]!, Colors.cyan[100]!, Colors.yellow[100]!],
      figuraColors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple],
      tamano: 300.0,
      tipo: TipoFigura.onda,
    ),
    'Escalonada': FiguraConfig(
      figura: 'Escalonada',
      puntosTotales: 36,
      gradientColors: [Colors.pink[100]!, Colors.purple[100]!, Colors.blue[100]!, Colors.cyan[100]!, Colors.yellow[100]!],
      figuraColors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple],
      tamano: 320.0,
      tipo: TipoFigura.escalonada,
    ),
  };
}

enum TipoFigura {
  circulo,
  circulo2,
  triangulo,
  triangulo2,
  cuadrado,
  cuadrado2,
  rectangulo,
  rectangulo2,
  estrella,
  estrella2,
  espiral,
  espiral2,
  espiralCuadrada,
  espiralCuadrada2,
  corazon,
  hexagono,
  rombo,
  pentagono,
  ovalo,
  onda,
  escalonada,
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

  Widget _buildInstructions(FiguraConfig config) {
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
            "¡Toca todos los puntos en orden para completar el ${config.figura.toLowerCase()}!",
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

class FiguraPoints extends StatefulWidget {
  final FiguraConfig config;

  const FiguraPoints({Key? key, required this.config}) : super(key: key);

  @override
  FiguraPointsState createState() => FiguraPointsState();
}

class FiguraPointsState extends State<FiguraPoints>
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

  void _generarPuntosFigura(Size screenSize) {
    puntos.clear();
    touched.clear();

    final double centerX = screenSize.width / 2;
    final double centerY = screenSize.height / 2;
    final double radio = widget.config.tamano / 2;

    switch (widget.config.tipo) {
      case TipoFigura.circulo:
        _generarCirculo(centerX, centerY, radio);
        break;
      case TipoFigura.circulo2:
        _generarCirculo2(centerX, centerY, radio);
        break;
      case TipoFigura.triangulo:
        _generarTriangulo(centerX, centerY, radio);
        break;
      case TipoFigura.triangulo2:
        _generarTriangulo2(centerX, centerY, radio);
        break;
      case TipoFigura.cuadrado:
        _generarCuadrado(centerX, centerY, radio);
        break;
      case TipoFigura.cuadrado2:
        _generarCuadrado2(centerX, centerY, radio);
        break;
      case TipoFigura.rectangulo:
        _generarRectangulo(centerX, centerY, radio);
        break;
      case TipoFigura.rectangulo2:
        _generarRectangulo2(centerX, centerY, radio);
        break;
      case TipoFigura.estrella:
        _generarEstrella(centerX, centerY, radio);
        break;
      case TipoFigura.estrella2:
        _generarEstrella2(centerX, centerY, radio);
        break;
      case TipoFigura.espiral:
        _generarEspiral(centerX, centerY, radio);
        break;
      case TipoFigura.espiral2:
        _generarEspiral2(centerX, centerY, radio);
        break;
      case TipoFigura.espiralCuadrada:
        _generarEspiralCuadrada(centerX, centerY, radio);
        break;
      case TipoFigura.espiralCuadrada2:
        _generarEspiralCuadrada2(centerX, centerY, radio);
        break;
      case TipoFigura.corazon:
        _generarCorazon(centerX, centerY, radio);
        break;
      case TipoFigura.hexagono:
        _generarHexagono(centerX, centerY, radio);
        break;
      case TipoFigura.rombo:
        _generarRombo(centerX, centerY, radio);
        break;
      case TipoFigura.pentagono:
        _generarPentagono(centerX, centerY, radio);
        break;
      case TipoFigura.ovalo:
        _generarOvalo(centerX, centerY, radio);
        break;
      case TipoFigura.onda:
        _generarOnda(centerX, centerY, radio);
        break;
      case TipoFigura.escalonada:
        _generarEscalonada(centerX, centerY, radio);
        break;
    }

    setState(() {
      currentIndex = 0;
      completado = false;
    });
  }

  void _generarCirculo(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double angle = 2 * pi * i / widget.config.puntosTotales;
      double x = centerX + radio * cos(angle);
      double y = centerY + radio * sin(angle);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarCirculo2(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double angle = 2 * pi * i / widget.config.puntosTotales;
      double x = centerX + radio * cos(angle);
      double y = centerY + radio * sin(angle);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarTriangulo(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double progress = i / (widget.config.puntosTotales - 1);
      int segment = (progress * 3).floor();
      double segmentProgress = (progress * 3) - segment;
      
      double x, y;
      switch (segment) {
        case 0: // Lado izquierdo
          x = centerX - radio * cos(pi / 3) * (1 - segmentProgress);
          y = centerY + radio * sin(pi / 3) * (1 - segmentProgress);
          break;
        case 1: // Lado derecho
          x = centerX + radio * cos(pi / 3) * segmentProgress;
          y = centerY + radio * sin(pi / 3) * (1 - segmentProgress);
          break;
        case 2: // Base
          x = centerX + radio * cos(pi / 3) * (1 - segmentProgress) - radio * cos(pi / 3) * segmentProgress;
          y = centerY - radio * 0.8 * segmentProgress;
          break;
        default:
          x = centerX;
          y = centerY;
      }
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarTriangulo2(double centerX, double centerY, double radio) {
    final top = Offset(centerX, centerY - radio);
    final bottomLeft = Offset(centerX - radio * 0.9, centerY + radio * 0.6);
    final bottomRight = Offset(centerX + radio * 0.9, centerY + radio * 0.6);
    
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
        puntos.add(Offset(x, y));
        touched.add(false);
      }
    }
  }

  void _generarCuadrado(double centerX, double centerY, double radio) {
    double lado = radio * 1.4;
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double progress = i / (widget.config.puntosTotales - 1);
      int segment = (progress * 4).floor();
      double segmentProgress = (progress * 4) - segment;
      
      double x, y;
      switch (segment) {
        case 0: // Arriba
          x = centerX - lado / 2 + lado * segmentProgress;
          y = centerY - lado / 2;
          break;
        case 1: // Derecha
          x = centerX + lado / 2;
          y = centerY - lado / 2 + lado * segmentProgress;
          break;
        case 2: // Abajo
          x = centerX + lado / 2 - lado * segmentProgress;
          y = centerY + lado / 2;
          break;
        case 3: // Izquierda
          x = centerX - lado / 2;
          y = centerY + lado / 2 - lado * segmentProgress;
          break;
        default:
          x = centerX;
          y = centerY;
      }
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarCuadrado2(double centerX, double centerY, double radio) {
    final topLeft = Offset(centerX - radio, centerY - radio);
    final topRight = Offset(centerX + radio, centerY - radio);
    final bottomRight = Offset(centerX + radio, centerY + radio);
    final bottomLeft = Offset(centerX - radio, centerY + radio);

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
        puntos.add(Offset(x, y));
        touched.add(false);
      }
    }
  }

  void _generarRectangulo(double centerX, double centerY, double radio) {
    double ancho = radio * 1.8;
    double alto = radio * 1.2;
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double progress = i / (widget.config.puntosTotales - 1);
      int segment = (progress * 4).floor();
      double segmentProgress = (progress * 4) - segment;
      
      double x, y;
      switch (segment) {
        case 0: // Arriba
          x = centerX - ancho / 2 + ancho * segmentProgress;
          y = centerY - alto / 2;
          break;
        case 1: // Derecha
          x = centerX + ancho / 2;
          y = centerY - alto / 2 + alto * segmentProgress;
          break;
        case 2: // Abajo
          x = centerX + ancho / 2 - ancho * segmentProgress;
          y = centerY + alto / 2;
          break;
        case 3: // Izquierda
          x = centerX - ancho / 2;
          y = centerY + alto / 2 - alto * segmentProgress;
          break;
        default:
          x = centerX;
          y = centerY;
      }
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarRectangulo2(double centerX, double centerY, double radio) {
    final ancho = radio * 1.4;
    final alto = radio;
    final topLeft = Offset(centerX - ancho, centerY - alto);
    final topRight = Offset(centerX + ancho, centerY - alto);
    final bottomRight = Offset(centerX + ancho, centerY + alto);
    final bottomLeft = Offset(centerX - ancho, centerY + alto);

    final sides = [
      [topLeft, topRight],
      [topRight, bottomRight],
      [bottomRight, bottomLeft],
      [bottomLeft, topLeft],
    ];

    const pointsPerSide = 10;
    for (final side in sides) {
      final start = side[0];
      final end = side[1];
      for (int i = 0; i < pointsPerSide; i++) {
        final t = (i + 1) / (pointsPerSide + 1);
        final x = start.dx + t * (end.dx - start.dx);
        final y = start.dy + t * (end.dy - start.dy);
        puntos.add(Offset(x, y));
        touched.add(false);
      }
    }
  }

  void _generarEstrella(double centerX, double centerY, double radio) {
    int puntas = 5;
    double radioInterno = radio * 0.4;
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double angle = 2 * pi * i / widget.config.puntosTotales;
      double currentRadio = i % 2 == 0 ? radio : radioInterno;
      double x = centerX + currentRadio * cos(angle - pi / 2);
      double y = centerY + currentRadio * sin(angle - pi / 2);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarEstrella2(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double angle = (i * pi / 5) - (pi / 2);
      double r = (i % 2 == 0) ? radio : radio / 2;
      double x = centerX + r * cos(angle);
      double y = centerY + r * sin(angle);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarEspiral(double centerX, double centerY, double radio) {
    int vueltas = 3;
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double progress = i / (widget.config.puntosTotales - 1);
      double angle = 2 * pi * vueltas * progress;
      double currentRadio = radio * progress;
      double x = centerX + currentRadio * cos(angle);
      double y = centerY + currentRadio * sin(angle);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarEspiral2(double centerX, double centerY, double radio) {
  double currentRadio = 15.0;
  double angle = 0.0;
  const double incrementoAngulo = 0.3;
  const int vueltas = 4;
  final int puntosPorVuelta = widget.config.puntosTotales ~/ vueltas;

  for (int i = 0; i < widget.config.puntosTotales; i++) {
    final x = currentRadio * cos(angle);
    final y = currentRadio * sin(angle);
    
    puntos.add(Offset(x, y) + Offset(centerX, centerY));
    touched.add(false);
    
    currentRadio += radio / widget.config.puntosTotales;
    angle += incrementoAngulo;
  }
}

  void _generarEspiralCuadrada(double centerX, double centerY, double radio) {
    int vueltas = 4;
    int puntosPorVuelta = widget.config.puntosTotales ~/ vueltas;
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      int vuelta = i ~/ puntosPorVuelta;
      double progress = (i % puntosPorVuelta) / puntosPorVuelta;
      double currentRadio = radio * (vuelta + 1) / vueltas;
      
      double x, y;
      int lado = (progress * 4).floor();
      double segmentProgress = (progress * 4) - lado;
      
      switch (lado) {
        case 0: // Arriba
          x = centerX - currentRadio + 2 * currentRadio * segmentProgress;
          y = centerY - currentRadio;
          break;
        case 1: // Derecha
          x = centerX + currentRadio;
          y = centerY - currentRadio + 2 * currentRadio * segmentProgress;
          break;
        case 2: // Abajo
          x = centerX + currentRadio - 2 * currentRadio * segmentProgress;
          y = centerY + currentRadio;
          break;
        case 3: // Izquierda
          x = centerX - currentRadio;
          y = centerY + currentRadio - 2 * currentRadio * segmentProgress;
          break;
        default:
          x = centerX;
          y = centerY;
      }
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarEspiralCuadrada2(double centerX, double centerY, double radio) {
    const int filas = 8;
    const int columnas = 8;
    final double tamanoCelda = radio * 0.9;
    
    double anchoTotal = (columnas - 1) * tamanoCelda;
    double altoTotal = (filas - 1) * tamanoCelda;
    
    double offsetX = centerX - anchoTotal / 2;
    double offsetY = centerY - altoTotal / 2;
    
    int inicioFila = 0, finFila = filas - 1;
    int inicioCol = 0, finCol = columnas - 1;
    
    while (inicioFila <= finFila && inicioCol <= finCol) {
      for (int i = inicioCol; i <= finCol; i++) {
        puntos.add(Offset(i * tamanoCelda + offsetX, inicioFila * tamanoCelda + offsetY));
        touched.add(false);
      }
      inicioFila++;
      
      for (int i = inicioFila; i <= finFila; i++) {
        puntos.add(Offset(finCol * tamanoCelda + offsetX, i * tamanoCelda + offsetY));
        touched.add(false);
      }
      finCol--;
      
      if (inicioFila <= finFila) {
        for (int i = finCol; i >= inicioCol; i--) {
          puntos.add(Offset(i * tamanoCelda + offsetX, finFila * tamanoCelda + offsetY));
          touched.add(false);
        }
        finFila--;
      }
      
      if (inicioCol <= finCol) {
        for (int i = finFila; i >= inicioFila; i--) {
          puntos.add(Offset(inicioCol * tamanoCelda + offsetX, i * tamanoCelda + offsetY));
          touched.add(false);
        }
        inicioCol++;
      }
    }
  }

  void _generarCorazon(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double t = 2 * pi * i / widget.config.puntosTotales;
      double x = (16 * pow(sin(t), 3)).toDouble();
      double y = 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t);
      // Normalizar y escalar
      x = centerX + x * radio / 16;
      y = centerY - y * radio / 16;
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarHexagono(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double angle = 2 * pi * i / 6;
      double x = centerX + radio * cos(angle);
      double y = centerY + radio * sin(angle);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarRombo(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double progress = i / (widget.config.puntosTotales - 1);
      int segment = (progress * 4).floor();
      double segmentProgress = (progress * 4) - segment;
      
      double x, y;
      switch (segment) {
        case 0: // Arriba a derecha
          x = centerX + radio * segmentProgress;
          y = centerY - radio * (1 - segmentProgress);
          break;
        case 1: // Derecha a abajo
          x = centerX + radio * (1 - segmentProgress);
          y = centerY + radio * segmentProgress;
          break;
        case 2: // Abajo a izquierda
          x = centerX - radio * segmentProgress;
          y = centerY + radio * (1 - segmentProgress);
          break;
        case 3: // Izquierda a arriba
          x = centerX - radio * (1 - segmentProgress);
          y = centerY - radio * segmentProgress;
          break;
        default:
          x = centerX;
          y = centerY;
      }
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarPentagono(double centerX, double centerY, double radio) {
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double angle = 2 * pi * i / 5 - pi / 2;
      double x = centerX + radio * cos(angle);
      double y = centerY + radio * sin(angle);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarOvalo(double centerX, double centerY, double radio) {
    double radioX = radio * 1.5;
    double radioY = radio * 1.0;
    for (int i = 0; i < widget.config.puntosTotales; i++) {
      double angle = 2 * pi * i / widget.config.puntosTotales;
      double x = centerX + radioX * cos(angle);
      double y = centerY + radioY * sin(angle);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarOnda(double centerX, double centerY, double radio) {
    final double longitud = radio * 3.5;
    final double inicioX = centerX - longitud / 2;
    final double separacionPuntos = longitud / 35;
    final double amplitud = radio * 0.5;
    const int numOndas = 4;

    for (double x = inicioX; x <= inicioX + longitud; x += separacionPuntos) {
      double y = centerY + amplitud * sin((x - inicioX) * (2 * pi * numOndas) / longitud);
      puntos.add(Offset(x, y));
      touched.add(false);
    }
  }

  void _generarEscalonada(double centerX, double centerY, double radio) {
    final double inicioX = centerX - radio;
    final double inicioY = centerY;
    final double lado = radio / 3;
    const int numEscalones = 3;
    final double desplazamientoX = radio * 1.3;
    
    double x1 = inicioX, x2 = inicioX + desplazamientoX;
    double y = inicioY;
    bool horizontal = true;
    
    for (int i = 0; i < numEscalones * 2; i++) {
      for (int j = 0; j < 3; j++) {
        puntos.add(Offset(x1, y));
        puntos.add(Offset(x2, y));
        touched.add(false);
        touched.add(false);
        if (horizontal) {
          x1 += lado / 2;
          x2 += lado / 2;
        } else {
          y += lado / 2;
        }
      }
      horizontal = !horizontal;
    }
  }

  void _manejarToque(Offset posicion) {
    if (completado || currentIndex >= puntos.length) return;

    Offset currentPoint = puntos[currentIndex];
    if ((posicion - currentPoint).distance < 30.0) {
      setState(() {
        touched[currentIndex] = true;
        currentIndex++;
      });

      _playBubbleSound();

      if (currentIndex == puntos.length) {
        completado = true;
        _confettiController.play();
        
        // CORRECCIÓN: Usar el nombre de la figura del config
        FiguraLevelManager.completeActivity(widget.config.figura);
        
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
              '¡Has completado el ${widget.config.figura.toLowerCase()}!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Cerrar diálogo
              Navigator.of(context).pop(); // Volver a selección de niveles
            },
            child: Text('Volver al Menú', style: TextStyle(fontSize: 16)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Cerrar diálogo
              
              final nextActivity = await FiguraLevelManager.getNextActivity(widget.config.figura);
              if (nextActivity != null && mounted) {
                // Navegar a la siguiente figura
                Navigator.of(context).pushReplacementNamed(nextActivity);
              } else {
                // Si no hay siguiente figura, mostrar mensaje y volver al menú
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('¡Felicidades!'),
                    content: Text('¡Has completado todas las figuras!'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Cerrar este diálogo
                          Navigator.of(context).pop(); // Volver al menú
                        },
                        child: Text('OK'),
                      ),
                    ],
                  ),
                );
              }
            },
            child: Text('Siguiente Figura',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    if (!_pointsInitialized && screenSize.width != 0) {
      _generarPuntosFigura(screenSize);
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
                painter: FiguraPainter(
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

class FiguraPainter extends CustomPainter {
  final List<Offset> puntos;
  final List<bool> touched;
  final int currentIndex;
  final double pulseValue;
  final FiguraConfig config;

  FiguraPainter({
    required this.puntos,
    required this.touched,
    required this.currentIndex,
    required this.pulseValue,
    required this.config,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Dibujar figura base
    if (puntos.isNotEmpty) {
      final pinturaBase = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;

      final path = Path()..moveTo(puntos.first.dx, puntos.first.dy);
      for (final punto in puntos.skip(1)) {
        path.lineTo(punto.dx, punto.dy);
      }
      path.close();
      canvas.drawPath(path, pinturaBase);

      // Dibujar progreso completado
      if (currentIndex > 0) {
        final coloresFigura = config.figuraColors;
        
        final pinturaCompletado = Paint()
          ..color = coloresFigura[0]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;

        final pathCompleted = Path()..moveTo(puntos.first.dx, puntos.first.dy);
        for (int i = 1; i < currentIndex; i++) {
          pathCompleted.lineTo(puntos[i].dx, puntos[i].dy);
        }

        canvas.drawPath(pathCompleted, pinturaCompletado);
      }
    }

    // Dibujar puntos
    for (int i = 0; i < puntos.length; i++) {
      final coloresFigura = config.figuraColors;

      Color pointColor;
      double pointSize;

      if (touched[i]) {
        pointColor = coloresFigura[i % coloresFigura.length];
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
  bool shouldRepaint(covariant FiguraPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex ||
        oldDelegate.pulseValue != pulseValue;
  }
}