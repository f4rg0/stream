import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'package:stream/OntapAlfanumerico/Abecedario/abecedario_home.dart';
import 'package:stream/OntapAlfanumerico/Numeros/numeros_home.dart';
import 'package:stream/OntapAlfanumerico/Vocales/vocales_home.dart';

class HomeOntapAlfanumerico extends StatefulWidget {
  @override
  _HomeOntapAlfanumericoState createState() => _HomeOntapAlfanumericoState();
}

class _HomeOntapAlfanumericoState extends State<HomeOntapAlfanumerico>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();
  late AnimationController _bounceController;
  
  bool _vocalesCompletado = false;
  bool _abecedarioCompletado = false;
  bool _numerosCompletado = false;

  final List<LevelData> levels = [
    LevelData(
      title: 'VOCALES',
      subtitle: 'A E I O U',
      icon: Icons.voice_chat,
      color: Color(0xFF58CC02),
      speechText: "Vamos a aprender las vocales",
      onTap: (context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Vocales_Home()),
      ),
    ),
    LevelData(
      title: 'ABECEDARIO',
      subtitle: 'A-Z con Ñ',
      icon: Icons.abc,
      color: Color(0xFF1CB0F6),
      speechText: "Vamos a aprender el abecedario",
      onTap: (context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Abecedario_Home()),
      ),
    ),
    LevelData(
      title: 'NÚMEROS',
      subtitle: '0-9',
      icon: Icons.numbers,
      color: Color(0xFFFF9600),
      speechText: "Vamos a aprender los números",
      onTap: (context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Numeros_Home()),
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    initTts();
    _checkCompletionStatus();
    _bounceController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  void initTts() async {
    await flutterTts.setLanguage("es-MX");
    await flutterTts.setSpeechRate(0.8);
    await flutterTts.setPitch(1.2);
  }

  Future<void> _checkCompletionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _vocalesCompletado = (prefs.getStringList('completed_vowels') ?? []).length >= 5;
      _abecedarioCompletado = (prefs.getStringList('completed_letters') ?? []).length >= 26;
      _numerosCompletado = (prefs.getStringList('completed_levels') ?? []).length >= 10;
    });
  }

  int get currentLevel {
    if (!_vocalesCompletado) return 0;
    if (!_abecedarioCompletado) return 1;
    if (!_numerosCompletado) return 2;
    return 2;
  }

  bool isLevelCompleted(int index) {
    switch (index) {
      case 0: return _vocalesCompletado;
      case 1: return _abecedarioCompletado;
      case 2: return _numerosCompletado;
      default: return false;
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF9C27B0),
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
    int totalCompleted = (_vocalesCompletado ? 1 : 0) + 
                        (_abecedarioCompletado ? 1 : 0) + 
                        (_numerosCompletado ? 1 : 0);
    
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
                  'Centro de Aprendizaje',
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
                        '$totalCompleted/3 Completados',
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

    // Alternar posición vertical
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
                  child: _buildLevelCircle(level, isActive, isCompleted, isLocked),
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

  Widget _buildLevelCircle(LevelData level, bool isActive, bool isCompleted, bool isLocked) {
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

  void _handleLevelTap(int levelIndex) async {
    final level = levels[levelIndex];
    
    if (levelIndex > currentLevel) {
      _showLockedDialog(
        context,
        'Completa ${levels[levelIndex - 1].title} primero',
      );
      return;
    }

    // Reproducir texto de speech antes de navegar
    await flutterTts.speak(level.speechText);
    level.onTap(context);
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
                backgroundColor: Color(0xFF9C27B0),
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
  final String speechText;
  final Function(BuildContext) onTap;

  LevelData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.speechText,
    required this.onTap,
  });
}