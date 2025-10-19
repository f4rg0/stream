import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;

class VocalesUneLineas extends StatefulWidget {
  @override
  _VocalesUneLineasState createState() => _VocalesUneLineasState();
}

class _VocalesUneLineasState extends State<VocalesUneLineas>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();
  
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _successController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _successAnimation;

  final ConfettiController _confettiController = ConfettiController();

  // Datos del juego usando la estructura mejorada
  final List<VocalMatch> _leftVocales = [];
  final List<VocalMatch> _rightEmojis = [];
  final List<LinePoints> _lines = [];
  final List<bool> _correctMatches = [];
  final List<int> _selectedIndexes = [];
  final List<int> _correctIds = [];

  // Datos estáticos de vocales
  final List<String> vocales = ['A', 'E', 'I', 'O', 'U'];
  final List<Color> coloresVocales = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.purple,
  ];

  final Map<String, List<String>> emojisVocales = {
    'A': ['🌳', '✈️', '🐝'],
    'E': ['🐘', '⭐', '🌽'],
    'I': ['🏝️', '🦎', '🦟'],
    'O': ['🦻🏻', '👁️', '🐻'],
    'U': ['🦄', '🍇', '💅🏻'],
  };

  final Map<String, List<String>> nombresEmojis = {
    'A': ['Arbol', 'Avión', 'Abejita'],
    'E': ['Elefante', 'Estrella', 'Elote'],
    'I': ['Isla', 'Iguana', 'Insecto'],
    'O': ['Oido', 'Ojo', 'Oso'],
    'U': ['Unicornio', 'Uvas', 'Uña'],
  };

  // Variables para el dibujo de líneas
  Offset _lineFirstPoint = Offset.zero;
  Offset _lineSecondPoint = Offset.zero;
  bool _isLeftSideItemPressed = false;
  int _leftSideItemIndexPressed = 0;

  @override
  void initState() {
    super.initState();
    initTts();
    initAnimations();
    setupGame();
    Future.delayed(Duration(milliseconds: 1500), () {
      _speakInstructions();
    });
  }

  void initTts() async {
    await flutterTts.setLanguage("es-MX");
    await flutterTts.setSpeechRate(0.7);
    await flutterTts.setPitch(1.2);
  }

  void initAnimations() {
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _successController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _successAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );
    
    _fadeController.forward();
    Future.delayed(Duration(milliseconds: 200), () {
      _scaleController.forward();
    });
  }

  void setupGame() {
    _leftVocales.clear();
    _rightEmojis.clear();
    _lines.clear();
    _correctMatches.clear();
    _selectedIndexes.clear();
    _correctIds.clear();

    // Tomar todas las 5 vocales para esta ronda
    List<String> roundVocales = vocales;
    
    // Crear las vocales del lado izquierdo
    for (int i = 0; i < roundVocales.length; i++) {
      String vocal = roundVocales[i];
      int randomIndex = math.Random().nextInt(emojisVocales[vocal]!.length);
      String emoji = emojisVocales[vocal]![randomIndex];
      String nombre = nombresEmojis[vocal]![randomIndex];
      
      _leftVocales.add(VocalMatch(
        id: i,
        vocal: vocal,
        emoji: emoji,
        nombre: nombre,
        color: coloresVocales[vocales.indexOf(vocal)],
      ));
    }

    // Crear los emojis del lado derecho (mezclados)
    _rightEmojis.addAll([..._leftVocales]);
    _rightEmojis.shuffle();

    // Inicializar lista de matches correctos
    _correctMatches.addAll(List.generate(_leftVocales.length, (index) => false));
  }

  void _speakInstructions() async {
    await flutterTts.speak("Une cada vocal con su imagen correspondiente");
  }

  void _speakVocal(String vocal) async {
    await flutterTts.speak("Vocal $vocal");
  }

  void _speakEmoji(String nombre) async {
    await flutterTts.speak(nombre);
  }

  // Manejo de eventos del pointer
  void _handlePointerDown(PointerDownEvent event, int index) {
    setState(() {
      _isLeftSideItemPressed = true;
      _leftSideItemIndexPressed = index;
      _removeExistingLine(_leftVocales, _leftSideItemIndexPressed);
      _lineFirstPoint = event.position;
      _selectedIndexes.add(index);
    });
  }

  void _handlePointerMove(PointerMoveEvent event) {
    setState(() {
      _lineSecondPoint = event.position;
    });
  }

  void _handlePointerUp(PointerUpEvent event, int index) {
    setState(() {
      _resetDrawing(index: index);
    });
  }

  void _handleDragAccept(DragTargetDetails<int> data, int index) {
    _checkMatching(data.data, index);
    _playConfetti();
  }

  void _removeExistingLine(List<VocalMatch> leftSide, int indexDown) {
    for (int i = 0; i < _lines.length; i++) {
      if (_lines[i].id == leftSide[indexDown].id) {
        _lines.removeAt(i);
        break;
      }
    }
  }

  void _resetDrawing({required int index}) {
    _isLeftSideItemPressed = false;
    _leftSideItemIndexPressed = 0;
    _lines.add(LinePoints(_lineFirstPoint, _lineSecondPoint, _leftVocales[index].id));
    _lineFirstPoint = Offset.zero;
    _lineSecondPoint = Offset.zero;
  }

  void _checkMatching(int leftId, int rightIndex) {
    VocalMatch rightEmoji = _rightEmojis[rightIndex];
    
    if (leftId == rightEmoji.id && !_correctIds.contains(leftId)) {
      _correctMatches[rightIndex] = true;
      _correctIds.add(leftId);
      _successController.forward().then((_) => _successController.reverse());
      flutterTts.speak("¡Correcto! ${rightEmoji.nombre} empieza con ${rightEmoji.vocal}");
    } else {
      _correctIds.remove(leftId);
      flutterTts.speak("Intenta de nuevo");
    }
    setState(() {});
  }

  void _playConfetti() {
    if (_correctMatches.every((element) => element)) {
      _confettiController.play();
      Future.delayed(Duration(milliseconds: 500), () {
        flutterTts.speak("¡Excelente! Completaste todas las conexiones");
      });
    }
  }

  void _resetGame() {
    setState(() {
      _lines.clear();
      _correctMatches.clear();
      _selectedIndexes.clear();
      _correctIds.clear();
      _lineFirstPoint = Offset.zero;
      _lineSecondPoint = Offset.zero;
      _isLeftSideItemPressed = false;
      _leftSideItemIndexPressed = 0;
    });
    setupGame();
    Future.delayed(Duration(milliseconds: 500), () {
      _speakInstructions();
    });
  }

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
    flutterTts.stop();
    _fadeController.dispose();
    _scaleController.dispose();
    _successController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade200,
              Colors.indigo.shade200,
              Colors.blue.shade200,
              Colors.cyan.shade200,
            ],
          ),
        ),
        child: CustomPaint(
          size: Size.infinite,
          painter: LinePainter(_lineFirstPoint, _lineSecondPoint),
          child: Stack(
            children: [
              SafeArea(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                   
                      Expanded(
                        child: _buildMainGameArea(),
                      ),
                    ],
                  ),
                ),
              ),
              // Confetti
              _buildCelebrationWidget(),
              // Líneas dibujadas
              ..._lines.map((line) => CustomPaint(
                painter: LinePainter(line.p1, line.p2),
              )).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.indigo.shade700,
                  size: 24,
                ),
              ),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Une las Líneas',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                  Text(
                    'Conecta vocales con imágenes',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedBuilder(
              animation: _successAnimation,
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  '${_correctIds.length}/5',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_successAnimation.value * 0.2),
                  child: child,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainGameArea() {
    return Row(
      children: [
        // Panel izquierdo con botones
        Container(
          width: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildControlButton(
                icon: Icons.refresh,
                text: 'Nuevo\nJuego',
                gradientColors: [
                  Colors.blue.shade400,
                  Colors.blue.shade600,
                ],
                onTap: _resetGame,
              ),
              SizedBox(height: 20),
              _buildControlButton(
                icon: Icons.volume_up,
                text: 'Ayuda',
                gradientColors: [
                  Colors.indigo.shade400,
                  Colors.indigo.shade600,
                ],
                onTap: _speakInstructions,
              ),
            ],
          ),
        ),
        
        // Área de juego principal
        Expanded(
          child: _buildGameArea(),
        ),
        
        // Panel derecho (puede usarse para futuras funcionalidades o dejar vacío)
        Container(
          width: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Puedes agregar más botones aquí si lo necesitas
              _buildControlButton(
                icon: Icons.info_outline,
                text: 'Info',
                gradientColors: [
                  Colors.green.shade400,
                  Colors.green.shade600,
                ],
                onTap: () {
                  // Acción para info
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String text,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(0.4),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
            SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Columna izquierda - Vocales
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  _leftVocales.length,
                  (index) => Draggable<int>(
                    data: _leftVocales[index].id,
                    feedback: SizedBox(),
                    child: Listener(
                      onPointerDown: (event) => _handlePointerDown(event, index),
                      onPointerMove: (event) => _handlePointerMove(event),
                      onPointerUp: (event) => _handlePointerUp(event, index),
                      child: _buildVocalWidget(index),
                    ),
                  ),
                ),
              ),
            ),
            // Columna derecha - Emojis
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  _rightEmojis.length,
                  (index) => DragTarget<int>(
                    onAcceptWithDetails: (data) => _handleDragAccept(data, index),
                    builder: (context, candidateData, rejectedData) => _buildEmojiWidget(index),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVocalWidget(int index) {
    VocalMatch vocal = _leftVocales[index];
    bool isConnected = _correctIds.contains(vocal.id);
    bool isSelected = _selectedIndexes.contains(index);

    return GestureDetector(
      onTap: () => _speakVocal(vocal.vocal),
      child: Container(
        margin: EdgeInsets.all(4),
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getLighterColor(vocal.color),
              _getDarkerColor(vocal.color),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isConnected ? Colors.green : (isSelected ? Colors.blue : Colors.transparent),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: vocal.color.withOpacity(0.4),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            vocal.vocal,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.3),
                  offset: Offset(1, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmojiWidget(int index) {
    VocalMatch emoji = _rightEmojis[index];
    bool isConnected = _correctIds.contains(emoji.id);

    return GestureDetector(
      onTap: () => _speakEmoji(emoji.nombre),
      child: Container(
        margin: EdgeInsets.all(4),
        padding: EdgeInsets.all(6),
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isConnected ? Colors.green : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            emoji.emoji,
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildCelebrationWidget() {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: _confettiController,
        blastDirection: math.pi / 2,
        maxBlastForce: 5,
        minBlastForce: 1,
        emissionFrequency: 0.1,
        numberOfParticles: 5,
        shouldLoop: false,
        gravity: 0.2,
      ),
    );
  }
}

// Clases de datos
class VocalMatch {
  final int id;
  final String vocal;
  final String emoji;
  final String nombre;
  final Color color;

  VocalMatch({
    required this.id,
    required this.vocal,
    required this.emoji,
    required this.nombre,
    required this.color,
  });
}

class LinePoints {
  final Offset p1;
  final Offset p2;
  final int id;

  LinePoints(this.p1, this.p2, this.id);
}

// CLASE MODIFICADA: LinePainter con efecto verde neón
class LinePainter extends CustomPainter {
  final Offset p1;
  final Offset p2;

  LinePainter(this.p1, this.p2);

  @override
  void paint(Canvas canvas, Size size) {
    if (p1 != Offset.zero && p2 != Offset.zero) {
      // Línea base blanca (más gruesa)
      final paintWhite = Paint()
        ..color = Colors.white
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round;
      
      // Línea principal verde neón
      final paintNeon = Paint()
        ..color = Color(0xFF00FF88)
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round;
      
      // Efecto de resplandor verde neón
      final paintGlow = Paint()
        ..color = Color(0xFF00FF88).withOpacity(0.3)
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4);
      
      // Dibujar en orden: resplandor, base blanca, línea neón
      canvas.drawLine(p1, p2, paintGlow);
      canvas.drawLine(p1, p2, paintWhite);
      canvas.drawLine(p1, p2, paintNeon);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}