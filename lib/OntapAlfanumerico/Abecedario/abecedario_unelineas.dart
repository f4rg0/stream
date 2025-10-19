import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;

class AbecedarioUneLineas extends StatefulWidget {
  @override
  _AbecedarioUneLineasState createState() => _AbecedarioUneLineasState();
}

class _AbecedarioUneLineasState extends State<AbecedarioUneLineas>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();
  
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _successController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _successAnimation;

  final ConfettiController _confettiController = ConfettiController();

  // Datos del juego
  final List<LetraMatch> _leftLetras = [];
  final List<LetraMatch> _rightEmojis = [];
  final List<LinePoints> _lines = [];
  final List<bool> _correctMatches = [];
  final List<int> _selectedIndexes = [];
  final List<int> _correctIds = [];

  // Datos estáticos del abecedario
  final List<String> letras = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'];
  
  final List<Color> coloresLetras = [
    Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
    Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
    Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
    Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
    Colors.brown, Colors.grey, Colors.blueGrey, Colors.redAccent,
    Colors.pinkAccent, Colors.purpleAccent, Colors.deepPurpleAccent,
    Colors.indigoAccent, Colors.blueAccent, Colors.lightBlueAccent,
  ];

  final Map<String, List<String>> emojisLetras = {
    'A': ['🍎', '✈️', '🐜', '🏹'],
    'B': ['🍌', '🐝', '📚', '⚽'],
    'C': ['🐱', '🍪', '🌵', '🎨'],
    'D': ['🐶', '🦕', '💎', '🚪'],
    'E': ['🐘', '🥚', '🦅', '📧'],
    'F': ['🐠', '🔦', '🌸', '🎏'],
    'G': ['🦒', '🍇', '🎁', '🥅'],
    'H': ['🐹', '🏠', '🎧', '❤️'],
    'I': ['🍦', '🦔', '🧊', '🔍'],
    'J': ['🧃', '🎯', '🪀', '✈️'],
    'K': ['🪁', '👑', '🔑', '🥝'],
    'L': ['🦁', '🍋', '💡', '🪜'],
    'M': ['🐵', '🍄', '🌙', '🎵'],
    'N': ['🥜', '🌃', '🔔', '🛏️'],
    'O': ['🐙', '🍊', '⭕', '👁️'],
    'P': ['🐧', '🍐', '🖼️', '📌'],
    'Q': ['👑', '🧀', '❓', '🦚'],
    'R': ['🐰', '🌈', '🤖', '🍚'],
    'S': ['🐍', '⭐', '🔈', '🧦'],
    'T': ['🐯', '🌲', '⏰', '🦃'],
    'U': ['🦄', '☂️', '👆', '🚪'],
    'V': ['🦄', '🥌', '🎻', '✌️'],
    'W': ['🐋', '🍉', '🪄', '🌊'],
    'X': ['🦂', '❌', '📦', '🥁'],
    'Y': ['🪀', '🎾', '✌️', '🌽'],
    'Z': ['🦓', '⚡', '🤐', '💤'],
  };

  final Map<String, List<String>> nombresEmojis = {
    'A': ['Manzana', 'Avión', 'Hormiga', 'Arco'],
    'B': ['Banana', 'Abeja', 'Libro', 'Balón'],
    'C': ['Gato', 'Galleta', 'Cactus', 'Crayones'],
    'D': ['Perro', 'Dinosaurio', 'Diamante', 'Puerta'],
    'E': ['Elefante', 'Huevo', 'Águila', 'Email'],
    'F': ['Pez', 'Linterna', 'Flor', 'Cometa'],
    'G': ['Jirafa', 'Uvas', 'Regalo', 'Portería'],
    'H': ['Hámster', 'Casa', 'Audífonos', 'Corazón'],
    'I': ['Helado', 'Erizo', 'Hielo', 'Lupa'],
    'J': ['Jugo', 'Diana', 'Yo-yo', 'Avión'],
    'K': ['Cometa', 'Corona', 'Llave', 'Kiwi'],
    'L': ['León', 'Limón', 'Bombilla', 'Escalera'],
    'M': ['Mono', 'Hongo', 'Luna', 'Música'],
    'N': ['Nuez', 'Noche', 'Campana', 'Cama'],
    'O': ['Pulpo', 'Naranja', 'Círculo', 'Ojo'],
    'P': ['Pingüino', 'Pera', 'Cuadro', 'Alfiler'],
    'Q': ['Reina', 'Queso', 'Pregunta', 'Pavo real'],
    'R': ['Conejo', 'Arcoíris', 'Robot', 'Arroz'],
    'S': ['Serpiente', 'Estrella', 'Altavoz', 'Calcetín'],
    'T': ['Tigre', 'Árbol', 'Reloj', 'Pavo'],
    'U': ['Unicornio', 'Paraguas', 'Dedo arriba', 'Uña'],
    'V': ['Vaca', 'Vela', 'Violín', 'Paz'],
    'W': ['Ballena', 'Sandía', 'Varita', 'Ola'],
    'X': ['Escorpión', 'Equis', 'Caja', 'Tambor'],
    'Y': ['Yo-yo', 'Yate', 'Yes', 'Maíz'],
    'Z': ['Cebra', 'Rayo', 'Boca cerrada', 'Dormir'],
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
    _leftLetras.clear();
    _rightEmojis.clear();
    _lines.clear();
    _correctMatches.clear();
    _selectedIndexes.clear();
    _correctIds.clear();

    // Seleccionar 5 letras aleatorias para esta ronda
    List<String> letrasSeleccionadas = [];
    List<String> letrasDisponibles = [...letras];
    
    for (int i = 0; i < 5; i++) {
      if (letrasDisponibles.isNotEmpty) {
        int randomIndex = math.Random().nextInt(letrasDisponibles.length);
        letrasSeleccionadas.add(letrasDisponibles.removeAt(randomIndex));
      }
    }

    // Crear las letras del lado izquierdo
    for (int i = 0; i < letrasSeleccionadas.length; i++) {
      String letra = letrasSeleccionadas[i];
      int randomIndex = math.Random().nextInt(emojisLetras[letra]!.length);
      String emoji = emojisLetras[letra]![randomIndex];
      String nombre = nombresEmojis[letra]![randomIndex];
      
      _leftLetras.add(LetraMatch(
        id: i,
        letra: letra,
        emoji: emoji,
        nombre: nombre,
        color: coloresLetras[letras.indexOf(letra)],
      ));
    }

    // Crear los emojis del lado derecho (mezclados)
    _rightEmojis.addAll([..._leftLetras]);
    _rightEmojis.shuffle();

    // Inicializar lista de matches correctos
    _correctMatches.addAll(List.generate(_leftLetras.length, (index) => false));
  }

  void _speakInstructions() async {
    await flutterTts.speak("Une cada letra con su imagen correspondiente");
  }

  void _speakLetra(String letra) async {
    await flutterTts.speak("Letra $letra");
  }

  void _speakEmoji(String nombre) async {
    await flutterTts.speak(nombre);
  }

  // Manejo de eventos del pointer
  void _handlePointerDown(PointerDownEvent event, int index) {
    setState(() {
      _isLeftSideItemPressed = true;
      _leftSideItemIndexPressed = index;
      _removeExistingLine(_leftLetras, _leftSideItemIndexPressed);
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

  void _removeExistingLine(List<LetraMatch> leftSide, int indexDown) {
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
    _lines.add(LinePoints(_lineFirstPoint, _lineSecondPoint, _leftLetras[index].id));
    _lineFirstPoint = Offset.zero;
    _lineSecondPoint = Offset.zero;
  }

  void _checkMatching(int leftId, int rightIndex) {
    LetraMatch rightEmoji = _rightEmojis[rightIndex];
    
    if (leftId == rightEmoji.id && !_correctIds.contains(leftId)) {
      _correctMatches[rightIndex] = true;
      _correctIds.add(leftId);
      _successController.forward().then((_) => _successController.reverse());
      flutterTts.speak("¡Correcto! ${rightEmoji.nombre} empieza con ${rightEmoji.letra}");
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
                     // _buildHeader(),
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
                    'Abecedario - Une las Líneas',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                  Text(
                    'Conecta letras con imágenes',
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
                  '${_correctIds.length}/${_leftLetras.length}',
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
        
        // Panel derecho
        Container(
          width: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildControlButton(
                icon: Icons.info_outline,
                text: 'Info',
                gradientColors: [
                  Colors.green.shade400,
                  Colors.green.shade600,
                ],
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("Juego del Abecedario"),
                      content: Text("Conecta cada letra con la imagen que comienza con esa letra."),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("OK"),
                        ),
                      ],
                    ),
                  );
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
            // Columna izquierda - Letras
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  _leftLetras.length,
                  (index) => Draggable<int>(
                    data: _leftLetras[index].id,
                    feedback: SizedBox(),
                    child: Listener(
                      onPointerDown: (event) => _handlePointerDown(event, index),
                      onPointerMove: (event) => _handlePointerMove(event),
                      onPointerUp: (event) => _handlePointerUp(event, index),
                      child: _buildLetraWidget(index),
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

  Widget _buildLetraWidget(int index) {
    LetraMatch letra = _leftLetras[index];
    bool isConnected = _correctIds.contains(letra.id);
    bool isSelected = _selectedIndexes.contains(index);

    return GestureDetector(
      onTap: () => _speakLetra(letra.letra),
      child: Container(
        margin: EdgeInsets.all(4),
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getLighterColor(letra.color),
              _getDarkerColor(letra.color),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isConnected ? Colors.green : (isSelected ? Colors.blue : Colors.transparent),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: letra.color.withOpacity(0.4),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            letra.letra,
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
    LetraMatch emoji = _rightEmojis[index];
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

// Clases de datos para el abecedario
class LetraMatch {
  final int id;
  final String letra;
  final String emoji;
  final String nombre;
  final Color color;

  LetraMatch({
    required this.id,
    required this.letra,
    required this.emoji,
    required this.nombre,
    required this.color,
  });
}

// Reutilizamos LinePoints y LinePainter del juego anterior
class LinePoints {
  final Offset p1;
  final Offset p2;
  final int id;

  LinePoints(this.p1, this.p2, this.id);
}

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