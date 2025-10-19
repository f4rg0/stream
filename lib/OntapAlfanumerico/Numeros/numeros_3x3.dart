import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';

class Numeros3x3 extends StatefulWidget {
  @override
  _Numeros3x3State createState() => _Numeros3x3State();
}

class _Numeros3x3State extends State<Numeros3x3> with TickerProviderStateMixin {
  final FlutterTts flutterTts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<String> characters = [];
  int correctSelections = 0;
  bool isUppercase = false;
  final List<String> numbers = '0123456789'.split('');
  final List<String> letters = 'abcdefghijklmnopqrstuvwxyz'.split('');
  final Random random = Random();

  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeGame();
    _speakInstructions();
    _initAnimations();
  }

  void _initAnimations() {
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _fadeController.forward();
    Future.delayed(Duration(milliseconds: 300), () {
      _scaleController.forward();
    });
  }

  void _initializeGame() {
    List<String> newCharacters = [];
    
    // Agregar 5 números aleatorios
    for (int i = 0; i < 5; i++) {
      newCharacters.add(numbers[random.nextInt(numbers.length)]);
    }
    
    // Agregar 4 letras aleatorias
    for (int i = 0; i < 4; i++) {
      newCharacters.add(letters[random.nextInt(letters.length)]);
    }
    
    newCharacters.shuffle();
    
    setState(() {
      characters = newCharacters;
      correctSelections = 0;
    });
  }

  void _speakInstructions() async {
    await flutterTts.speak("Toca solo los números. Si tocas una letra el juego se reiniciará");
  }

  void _playBubbleSound() async {
    await _audioPlayer.play(AssetSource('sounds/burbujas.mp3'));
  }

  void _playErrorSound() async {
    await _audioPlayer.play(AssetSource('sounds/error.mp3'));
  }

  void _handleCharacterTap(int index) {
    String character = characters[index];

    if (numbers.contains(character)) {
      _playBubbleSound();
      setState(() {
        characters[index] = ' ';
        correctSelections++;
      });
      
      if (correctSelections == 5) {
        flutterTts.speak("¡Felicidades! Completaste el juego");
        Future.delayed(Duration(milliseconds: 1500), () {
          _initializeGame();
        });
      }
    } else {
      _playErrorSound();
      flutterTts.speak("Incorrecto. Se reinicia el juego");
      _initializeGame();
    }
  }

  void _toggleCase() {
    setState(() {
      isUppercase = !isUppercase;
    });
  }

  // Funciones auxiliares para crear variaciones de color
  Color _getLighterColor(Color baseColor) {
    return Color.fromARGB(
      baseColor.alpha,
      (baseColor.red + 80).clamp(0, 255),
      (baseColor.green + 80).clamp(0, 255),
      (baseColor.blue + 80).clamp(0, 255),
    );
  }

  Color _getDarkerColor(Color baseColor) {
    return Color.fromARGB(
      baseColor.alpha,
      (baseColor.red - 50).clamp(0, 255),
      (baseColor.green - 50).clamp(0, 255),
      (baseColor.blue - 50).clamp(0, 255),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.shade200,
              Colors.red.shade200,
              Colors.pink.shade200,
              Colors.purple.shade200,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: EdgeInsets.all(isSmallScreen ? 12.0 : 20.0),
              child: Column(
                children: [
                  SizedBox(height: isSmallScreen ? 10 : 30),
                  Expanded(
                    child: _buildMainContent(isSmallScreen),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(bool isSmallScreen) {
    return Row(
      children: [
        // Botón izquierdo - Cambiar mayúsculas/minúsculas (ahora para letras)
        Expanded(
          flex: 1,
          child: _buildLeftButton(isSmallScreen),
        ),
        
        SizedBox(width: isSmallScreen ? 8 : 15),
        
        // Contenedor del juego 3x3
        Expanded(
          flex: 2,
          child: _buildGameContainer(isSmallScreen),
        ),
        
        SizedBox(width: isSmallScreen ? 8 : 15),
        
        // Botón derecho - Reiniciar
        Expanded(
          flex: 1,
          child: _buildRightButton(isSmallScreen),
        ),
      ],
    );
  }

  Widget _buildLeftButton(bool isSmallScreen) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getLighterColor(Color(0xFF4CAF50)),
              _getDarkerColor(Color(0xFF4CAF50)),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF4CAF50).withOpacity(0.4),
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _toggleCase,
            child: Padding(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.text_format,
                    size: isSmallScreen ? 28 : 32,
                    color: Colors.white,
                  ),
                  SizedBox(height: isSmallScreen ? 6 : 10),
                  Text(
                    isUppercase ? 'MAYÚSCULAS' : 'MINÚSCULAS',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'CenturyGothic',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRightButton(bool isSmallScreen) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getLighterColor(Color(0xFFFF9800)),
              _getDarkerColor(Color(0xFFFF9800)),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFFF9800).withOpacity(0.4),
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _initializeGame,
            child: Padding(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.refresh,
                    size: isSmallScreen ? 28 : 32,
                    color: Colors.white,
                  ),
                  SizedBox(height: isSmallScreen ? 6 : 10),
                  Text(
                    'REINICIAR',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'CenturyGothic',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameContainer(bool isSmallScreen) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        height: isSmallScreen ? 280 : 340,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(isSmallScreen ? 20 : 36),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 4,
              crossAxisSpacing: 20,
              childAspectRatio: 1.0,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _handleCharacterTap(index),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _getTileGradient(characters[index]),
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      characters[index] == ' ' ? '✓' : 
                      // Aplicar mayúsculas/minúsculas solo a las letras
                      (numbers.contains(characters[index]) 
                          ? characters[index] 
                          : (isUppercase 
                              ? characters[index].toUpperCase() 
                              : characters[index].toLowerCase())),
                      style: TextStyle(
                        fontSize: isSmallScreen ? 28 : 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'CenturyGothic',
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.3),
                            offset: Offset(1, 1),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Color> _getTileGradient(String character) {
    if (character == ' ') {
      return [Color(0xFF4CAF50), Color(0xFF388E3C)]; // Verde para completado
    }
    if (numbers.contains(character)) {
      return [Color(0xFF2196F3), Color(0xFF1976D2)]; // Azul para números
    }
    return [Color(0xFFE91E63), Color(0xFFC2185B)]; // Rosa para letras
  }
}