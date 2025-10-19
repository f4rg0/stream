import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class LobbyGrafomotricidad extends StatelessWidget {
  const LobbyGrafomotricidad({super.key});

  @override
  Widget build(BuildContext context) {
    return const LobbyScreen();
  }
}

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> with TickerProviderStateMixin {
  bool _lineasCompletado = false;
  bool _verticalesCompletado = false;
  bool _diagonalesCompletado = false;
  bool _diagonalesInversasCompletado = false;
  bool _figurasCompletado = false;
  late AnimationController _bounceController;

  final List<LevelData> levels = [
    LevelData(
      title: 'Líneas',
      subtitle: 'Horizontales',
      icon: Icons.horizontal_rule,
      color: Color(0xFF58CC02),
      route: 'level_selection_lineas',
    ),
    LevelData(
      title: 'Líneas',
      subtitle: 'Verticales',
      icon: Icons.vertical_align_center,
      color: Color(0xFF58CC02),
      route: 'level_selection_lineas_verticales',
    ),
    LevelData(
      title: 'Diagonales',
      subtitle: 'Inclinadas',
      icon: Icons.trending_up,
      color: Color(0xFF1CB0F6),
      route: 'level_selection_lineas_diagonales',
    ),
    LevelData(
      title: 'Diagonales',
      subtitle: 'Inversas',
      icon: Icons.trending_down,
      color: Color(0xFF1CB0F6),
      route: 'level_selection_lineas_diagonales_inversas',
    ),
    LevelData(
      title: 'Figuras',
      subtitle: 'Formas',
      icon: Icons.category,
      color: Color(0xFFFF9600),
      route: 'level_selection_figuras',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkCompletionStatus();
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

  Future<void> _checkCompletionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Verificar líneas horizontales
      List<String> completedLineas = prefs.getStringList('completed_lineas') ?? [];
      _lineasCompletado = completedLineas.contains('linea_1') &&
                         completedLineas.contains('linea_2') &&
                         completedLineas.contains('linea_3') &&
                         completedLineas.contains('linea_4');
      
      // Verificar líneas verticales
      List<String> completedVerticales = prefs.getStringList('completed_lineas_verticales') ?? [];
      _verticalesCompletado = completedVerticales.contains('linea_vertical_1') &&
                             completedVerticales.contains('linea_vertical_2') &&
                             completedVerticales.contains('linea_vertical_3') &&
                             completedVerticales.contains('linea_vertical_4') &&
                             completedVerticales.contains('linea_vertical_5');
      
      // Verificar diagonales
      List<String> completedDiagonales = prefs.getStringList('completed_lineas_diagonales') ?? [];
      _diagonalesCompletado = completedDiagonales.contains('linea_diagonal_1') &&
                             completedDiagonales.contains('linea_diagonal_2') &&
                             completedDiagonales.contains('linea_diagonal_3') &&
                             completedDiagonales.contains('linea_diagonal_4') &&
                             completedDiagonales.contains('linea_diagonal_5');
      
      // Verificar diagonales inversas
      List<String> completedDiagonalesInversas = prefs.getStringList('completed_lineas_diagonales_inversas') ?? [];
      _diagonalesInversasCompletado = completedDiagonalesInversas.contains('linea_diagonal_inversa_1') &&
                                     completedDiagonalesInversas.contains('linea_diagonal_inversa_2') &&
                                     completedDiagonalesInversas.contains('linea_diagonal_inversa_3') &&
                                     completedDiagonalesInversas.contains('linea_diagonal_inversa_4') &&
                                     completedDiagonalesInversas.contains('linea_diagonal_inversa_5');
      
      // Verificar figuras (se considera completado si al menos se completó una figura)
      List<String> completedFiguras = prefs.getStringList('completed_figuras') ?? [];
      _figurasCompletado = completedFiguras.isNotEmpty;
    });
  }

  int get currentLevel {
    if (!_lineasCompletado) return 0;
    if (!_verticalesCompletado) return 1;
    if (!_diagonalesCompletado) return 2;
    if (!_diagonalesInversasCompletado) return 3;
    return 4; // Cuando todo esté completo, el último nivel activo es figuras
  }

  bool isLevelCompleted(int index) {
    switch (index) {
      case 0: return _lineasCompletado;
      case 1: return _verticalesCompletado;
      case 2: return _diagonalesCompletado;
      case 3: return _diagonalesInversasCompletado;
      case 4: return _figurasCompletado;
      default: return false;
    }
  }

  bool isLevelLocked(int index) {
    return index > currentLevel;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF2196F3),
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
    int totalCompleted = (_lineasCompletado ? 1 : 0) + 
                        (_verticalesCompletado ? 1 : 0) + 
                        (_diagonalesCompletado ? 1 : 0) + 
                        (_diagonalesInversasCompletado ? 1 : 0) +
                        (_figurasCompletado ? 1 : 0);
    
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
                  'Grafomotricidad',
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
                        '$totalCompleted/5',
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
    final isLocked = isLevelLocked(levelIndex);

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
    if (isLevelLocked(levelIndex)) {
      String requiredLevel = '';
      switch (levelIndex) {
        case 1: requiredLevel = 'Líneas Horizontales'; break;
        case 2: requiredLevel = 'Líneas Verticales'; break;
        case 3: requiredLevel = 'Diagonales Inclinadas'; break;
        case 4: requiredLevel = 'Diagonales Inversas'; break;
        default: requiredLevel = 'el nivel anterior';
      }
      
      _showLockedDialog(
        context,
        'Completa $requiredLevel primero',
      );
      return;
    }

    Navigator.pushNamed(context, levels[levelIndex].route)
        .then((_) => _checkCompletionStatus());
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
                backgroundColor: Color(0xFF2196F3),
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

  LevelData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}