import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;

class NumerosUneLineas extends StatefulWidget {
  @override
  _NumerosUneLineasState createState() => _NumerosUneLineasState();
}

class _NumerosUneLineasState extends State<NumerosUneLineas>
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
  final List<NumeroMatch> _leftNumeros = [];
  final List<NumeroMatch> _rightEmojis = [];
  final List<LinePoints> _lines = [];
  final List<int> _correctIds = [];
  final List<int> _selectedIndexes = [];

  // Todos los números del 0 al 9
  final List<String> todosNumeros = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  final List<Color> coloresNumeros = [
    Color(0xFFFF6B6B), // Rojo coral - 0
    Color(0xFF4ECDC4), // Verde azulado - 1
    Color(0xFF45B7D1), // Azul claro - 2
    Color(0xFFF9A826), // Naranja - 3
    Color(0xFFA593E0), // Púrpura suave - 4
    Color(0xFF2ECC71), // Verde - 5
    Color(0xFF9B59B6), // Púrpura - 6
    Color(0xFFE74C3C), // Rojo - 7
    Color(0xFF3498DB), // Azul - 8
    Color(0xFF1ABC9C), // Verde agua - 9
  ];

  final Map<String, List<String>> emojisNumeros = {
    '0': ['⭕', '🕳️', '🥚', '💫', '⚪'],
    '1': ['🚩', '🕯️', '✏️', '🔢', '🏆'],
    '2': ['🦢', '👁️', '👂', '🥈', '🎯'],
    '3': ['🔺', '👂', '🎵', '🥉', '📐'],
    '4': ['🍀', '🍃', '🎏', '🚩', '🏗️'],
    '5': ['⭐', '🌟', '✨', '🎖️', '📅'],
    '6': ['🐞', '🎱', '🍒', '🎲', '🔴'],
    '7': ['🌈', '🎨', '🏳️', '📊', '🔮'],
    '8': ['⛄', '🔘', '👓', '∞', '🍩'],
    '9': ['🎈', '🦠', '🌀', '🌍', '🏀'],
  };

  final Map<String, List<String>> nombresEmojis = {
    '0': ['Círculo', 'Agujero', 'Huevo', 'Espiral', 'Bola'],
    '1': ['Bandera', 'Vela', 'Lápiz', 'Número uno', 'Trofeo'],
    '2': ['Cisne', 'Ojo', 'Oreja', 'Medalla plata', 'Diana'],
    '3': ['Triángulo', 'Orejas', 'Notas musicales', 'Medalla bronce', 'Triángulo'],
    '4': ['Trébol', 'Hoja', 'Cometa', 'Bandera cuadrada', 'Edificio'],
    '5': ['Estrella', 'Estrella brillante', 'Brillo', 'Medalla', 'Calendario'],
    '6': ['Mariquita', 'Bola de billar', 'Cerezas', 'Dado', 'Círculo rojo'],
    '7': ['Arcoíris', 'Paleta de colores', 'Bandera', 'Gráfica', 'Bola mágica'],
    '8': ['Muñeco de nieve', 'Botón', 'Lentes', 'Infinito', 'Dona'],
    '9': ['Globo', 'Célula', 'Remolino', 'Planeta Tierra', 'Balón'],
  };

  // Variables para el control de rondas
  List<String> _numerosDisponibles = [];
  List<String> _numerosRondaActual = [];
  int _rondaActual = 1;
  int _totalRondas = 0;
  bool _mostrarBotonSiguiente = false;

  // Variables para el dibujo de líneas
  Offset _lineFirstPoint = Offset.zero;
  Offset _lineSecondPoint = Offset.zero;
  bool _isLeftSideItemPressed = false;
  int _leftSideItemIndexPressed = 0;
  bool _gameCompleted = false;

  @override
  void initState() {
    super.initState();
    initTts();
    initAnimations();
    _inicializarJuego();
    Future.delayed(Duration(milliseconds: 1500), () {
      _speakInstructions();
    });
  }

  void _inicializarJuego() {
    _numerosDisponibles = List.from(todosNumeros);
    _rondaActual = 1;
    _totalRondas = (todosNumeros.length / 5).ceil();
    _setupRonda();
  }

  void initTts() async {
    await flutterTts.setLanguage("es-MX");
    await flutterTts.setSpeechRate(0.65);
    await flutterTts.setPitch(1.1);
    await flutterTts.setVolume(1.0);
  }

  void initAnimations() {
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _successController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOutCirc),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _successAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );
    
    _fadeController.forward();
    Future.delayed(Duration(milliseconds: 300), () {
      _scaleController.forward();
    });
  }

  void _setupRonda() {
    _leftNumeros.clear();
    _rightEmojis.clear();
    _lines.clear();
    _correctIds.clear();
    _selectedIndexes.clear();
    _mostrarBotonSiguiente = false;
    _gameCompleted = false;

    // Tomar 5 números aleatorios de los disponibles
    _numerosRondaActual = _obtenerNumerosParaRonda();
    
    // Crear los números del lado izquierdo para esta ronda
    for (int i = 0; i < _numerosRondaActual.length; i++) {
      String numero = _numerosRondaActual[i];
      int randomIndex = math.Random().nextInt(emojisNumeros[numero]!.length);
      String emoji = emojisNumeros[numero]![randomIndex];
      String nombre = nombresEmojis[numero]![randomIndex];
      
      _leftNumeros.add(NumeroMatch(
        id: i,
        numero: numero,
        emoji: emoji,
        nombre: nombre,
        color: coloresNumeros[todosNumeros.indexOf(numero)],
      ));
    }

    // Crear los emojis del lado derecho (mezclados)
    _rightEmojis.addAll([..._leftNumeros]);
    _rightEmojis.shuffle();
  }

  List<String> _obtenerNumerosParaRonda() {
    if (_numerosDisponibles.length <= 5) {
      // Si quedan 5 o menos, usar todos los que quedan
      List<String> rondaFinal = List.from(_numerosDisponibles);
      _numerosDisponibles.clear();
      return rondaFinal;
    } else {
      // Tomar 5 números aleatorios de los disponibles
      List<String> numerosRonda = [];
      List<String> disponiblesTemp = List.from(_numerosDisponibles);
      
      for (int i = 0; i < 5; i++) {
        if (disponiblesTemp.isEmpty) break;
        int randomIndex = math.Random().nextInt(disponiblesTemp.length);
        numerosRonda.add(disponiblesTemp[randomIndex]);
        disponiblesTemp.removeAt(randomIndex);
      }
      
      // Remover los seleccionados de los disponibles
      _numerosDisponibles.removeWhere((numero) => numerosRonda.contains(numero));
      
      return numerosRonda;
    }
  }

  void _siguienteRonda() {
    if (_numerosDisponibles.isEmpty) {
      // Juego completado
      _gameCompleted = true;
      _playConfetti();
      Future.delayed(Duration(milliseconds: 1000), () {
        flutterTts.speak("¡Felicidades! Completaste todos los números del 0 al 9");
      });
    } else {
      _rondaActual++;
      _setupRonda();
      Future.delayed(Duration(milliseconds: 500), () {
        _speakInstructions();
      });
    }
    setState(() {});
  }

  void _speakInstructions() async {
    if (_gameCompleted) {
      await flutterTts.speak("¡Juego completado! Has unido todos los números");
    } else {
      await flutterTts.speak("Ronda $_rondaActual. Une cada número con su imagen correspondiente");
    }
  }

  void _speakNumero(String numero) async {
    await flutterTts.speak("Número $numero");
  }

  void _speakEmoji(String nombre) async {
    await flutterTts.speak(nombre);
  }

  // Manejo de eventos del pointer
  void _handlePointerDown(PointerDownEvent event, int index) {
    if (_gameCompleted || _mostrarBotonSiguiente) return;
    
    setState(() {
      _isLeftSideItemPressed = true;
      _leftSideItemIndexPressed = index;
      _removeExistingLine(_leftNumeros[index].id);
      _lineFirstPoint = event.position;
      _selectedIndexes.add(index);
      _speakNumero(_leftNumeros[index].numero);
    });
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_isLeftSideItemPressed) {
      setState(() {
        _lineSecondPoint = event.position;
      });
    }
  }

  void _handlePointerUp(PointerUpEvent event, int index) {
    if (!_isLeftSideItemPressed) return;
    
    setState(() {
      _resetDrawing(index: index);
    });
  }

  void _handleDragAccept(DragTargetDetails<int> data, int index) {
    _checkMatching(data.data, index);
  }

  void _removeExistingLine(int id) {
    _lines.removeWhere((line) => line.id == id);
  }

  void _resetDrawing({required int index}) {
    _isLeftSideItemPressed = false;
    _lines.add(LinePoints(_lineFirstPoint, _lineSecondPoint, _leftNumeros[index].id));
    _lineFirstPoint = Offset.zero;
    _lineSecondPoint = Offset.zero;
    _selectedIndexes.remove(index);
  }

  void _checkMatching(int leftId, int rightIndex) {
    if (_gameCompleted || _mostrarBotonSiguiente) return;
    
    NumeroMatch rightEmoji = _rightEmojis[rightIndex];
    
    if (leftId == rightEmoji.id && !_correctIds.contains(leftId)) {
      setState(() {
        _correctIds.add(leftId);
        _successController.forward().then((_) => _successController.reverse());
      });
      
      _playSuccessSound(rightEmoji);
      _checkRondaCompletion();
    } else {
      _playErrorSound();
    }
  }

  void _playSuccessSound(NumeroMatch emoji) async {
    await flutterTts.speak("¡Correcto! ${emoji.nombre} representa el número ${emoji.numero}");
  }

  void _playErrorSound() async {
    await flutterTts.speak("Intenta de nuevo");
  }

  void _checkRondaCompletion() {
    if (_correctIds.length == _numerosRondaActual.length) {
      _mostrarBotonSiguiente = true;
      _playConfetti();
      Future.delayed(Duration(milliseconds: 1000), () {
        if (_numerosDisponibles.isEmpty) {
          flutterTts.speak("¡Excelente! Completaste todos los números. ¡Eres un campeón!");
        } else {
          flutterTts.speak("¡Ronda $_rondaActual completada! Toca siguiente para continuar");
        }
      });
    }
  }

  void _playConfetti() {
    _confettiController.play();
  }

  void _resetGame() {
    setState(() {
      _lines.clear();
      _correctIds.clear();
      _selectedIndexes.clear();
      _lineFirstPoint = Offset.zero;
      _lineSecondPoint = Offset.zero;
      _isLeftSideItemPressed = false;
      _leftSideItemIndexPressed = 0;
      _gameCompleted = false;
      _mostrarBotonSiguiente = false;
    });
    _inicializarJuego();
    Future.delayed(Duration(milliseconds: 500), () {
      _speakInstructions();
    });
  }

  void _showHelp() async {
    await flutterTts.speak("Arrastra desde cada número hacia la imagen que lo representa. Toca cualquier elemento para escuchar su nombre. Cada ronda tiene 5 números diferentes");
  }

  Color _getLighterColor(Color baseColor) {
    return Color.lerp(baseColor, Colors.white, 0.3)!;
  }

  Color _getDarkerColor(Color baseColor) {
    return Color.lerp(baseColor, Colors.black, 0.2)!;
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
              Color(0xFF667EEA),
              Color(0xFF764BA2),
              Color(0xFFF093FB),
              Color(0xFFF5576C),
            ],
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Fondo decorativo
            _buildBackground(),
            
            // Líneas dibujadas permanentes
            ..._lines.map((line) => CustomPaint(
              painter: LinePainter(line.p1, line.p2, isPermanent: true),
            )).toList(),
            
            // Línea temporal en dibujo
            if (_isLeftSideItemPressed)
              CustomPaint(
                painter: LinePainter(_lineFirstPoint, _lineSecondPoint, isPermanent: false),
              ),

            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                   // _buildHeader(),
                    SizedBox(height: 10),
                    Expanded(
                      child: _buildMainGameArea(),
                    ),
                    if (_mostrarBotonSiguiente) _buildBotonSiguiente(),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            
            // Confetti
            _buildCelebrationWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _BackgroundPainter(),
      ),
    );
  }

  Widget _buildHeader() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        margin: EdgeInsets.all(16),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            // Botón de retroceso
            _buildIconButton(
              icon: Icons.arrow_back_rounded,
              color: Colors.indigo,
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(width: 16),
            
            // Título y progreso
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ronda $_rondaActual/$_totalRondas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Une los Números',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            
            // Contador de progreso
            AnimatedBuilder(
              animation: _successAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_successAnimation.value * 0.3),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade400, Colors.green.shade600],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.shade300.withOpacity(0.5),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      '${_correctIds.length}/${_numerosRondaActual.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonSiguiente() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 100),
        child: ElevatedButton(
          onPressed: _siguienteRonda,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 8,
            shadowColor: Colors.green.withOpacity(0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_forward_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text(
                _numerosDisponibles.isEmpty ? "Completar" : "Siguiente Ronda",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: color,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildMainGameArea() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Row(
        children: [
          // Panel de control izquierdo
          _buildControlPanel(),
          
          // Área de juego principal
          Expanded(
            child: _buildGameArea(),
          ),
          
          // Panel derecho
          _buildInfoPanel(),
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      width: 80,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildControlButton(
            icon: Icons.refresh_rounded,
            text: 'Reiniciar',
            colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
            onTap: _resetGame,
          ),
          SizedBox(height: 15),
          _buildControlButton(
            icon: Icons.help_outline_rounded,
            text: 'Ayuda',
            colors: [Color(0xFFFF6B6B), Color(0xFFEE5A52)],
            onTap: _showHelp,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPanel() {
    return Container(
      width: 80,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildControlButton(
            icon: Icons.volume_up_rounded,
            text: 'Instrucciones',
            colors: [Color(0xFFA593E0), Color(0xFF8B7BBA)],
            onTap: _speakInstructions,
          ),
          SizedBox(height: 15),
          _buildControlButton(
            icon: Icons.celebration_rounded,
            text: 'Celebrar',
            colors: [Color(0xFFF9A826), Color(0xFFEB8A0C)],
            onTap: _playConfetti,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String text,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.4),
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
              size: 20,
            ),
            SizedBox(height: 4),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameArea() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Columna izquierda - Números
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    _leftNumeros.length,
                    (index) => Draggable<int>(
                      data: _leftNumeros[index].id,
                      feedback: _buildNumeroWidget(index, isDragging: true),
                      childWhenDragging: _buildNumeroWidget(index, isDisabled: true),
                      child: Listener(
                        onPointerDown: (event) => _handlePointerDown(event, index),
                        onPointerMove: _handlePointerMove,
                        onPointerUp: (event) => _handlePointerUp(event, index),
                        child: _buildNumeroWidget(index),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Línea divisoria decorativa
              Container(
                width: 3,
                margin: EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.white54, Colors.transparent],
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
                      builder: (context, candidateData, rejectedData) => 
                          _buildEmojiWidget(index, isTarget: candidateData.isNotEmpty),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNumeroWidget(int index, {bool isDragging = false, bool isDisabled = false}) {
    NumeroMatch numero = _leftNumeros[index];
    bool isConnected = _correctIds.contains(numero.id);
    bool isSelected = _selectedIndexes.contains(index);

    double scale = isDragging ? 1.2 : 1.0;
    double opacity = isDisabled ? 0.5 : 1.0;

    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: opacity,
        child: GestureDetector(
          onTap: () => _speakNumero(numero.numero),
          child: Container(
            margin: EdgeInsets.all(4),
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getLighterColor(numero.color),
                  _getDarkerColor(numero.color),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isConnected ? Colors.green : 
                       isSelected ? Colors.blue.shade400 : 
                       Colors.white.withOpacity(0.8),
                width: isConnected ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: numero.color.withOpacity(isDragging ? 0.6 : 0.4),
                  blurRadius: isDragging ? 12 : 6,
                  offset: Offset(0, isDragging ? 6 : 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                numero.numero,
                style: TextStyle(
                  fontSize: 20,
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
        ),
      ),
    );
  }

  Widget _buildEmojiWidget(int index, {bool isTarget = false}) {
    NumeroMatch emoji = _rightEmojis[index];
    bool isConnected = _correctIds.contains(emoji.id);

    return GestureDetector(
      onTap: () => _speakEmoji(emoji.nombre),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        margin: EdgeInsets.all(4),
        padding: EdgeInsets.all(8),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isConnected ? Colors.green : 
                   isTarget ? Colors.blue.shade400 : 
                   Colors.grey.shade300,
            width: isConnected ? 3 : (isTarget ? 3 : 2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isTarget ? 0.2 : 0.1),
              blurRadius: isTarget ? 12 : 6,
              offset: Offset(0, isTarget ? 4 : 2),
            ),
          ],
        ),
        child: Transform.scale(
          scale: isTarget ? 1.1 : 1.0,
          child: Center(
            child: Text(
              emoji.emoji,
              style: TextStyle(fontSize: 18),
            ),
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
        maxBlastForce: 8,
        minBlastForce: 3,
        emissionFrequency: 0.05,
        numberOfParticles: 20,
        shouldLoop: false,
        gravity: 0.3,
        colors: const [
          Colors.green,
          Colors.blue,
          Colors.pink,
          Colors.orange,
          Colors.purple,
        ],
      ),
    );
  }
}

// Clases de datos para números
class NumeroMatch {
  final int id;
  final String numero;
  final String emoji;
  final String nombre;
  final Color color;

  NumeroMatch({
    required this.id,
    required this.numero,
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

// Fondo decorativo
class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.05),
          Colors.white.withOpacity(0.02),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));
    
    // Dibujar círculos decorativos en el fondo
    for (int i = 0; i < 8; i++) {
      final circlePaint = Paint()
        ..color = Colors.white.withOpacity(0.03)
        ..style = PaintingStyle.fill;
      
      double x = size.width * (0.1 + 0.8 * math.Random().nextDouble());
      double y = size.height * (0.1 + 0.8 * math.Random().nextDouble());
      double radius = 30 + 50 * math.Random().nextDouble();
      
      canvas.drawCircle(Offset(x, y), radius, circlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// LinePainter mejorado con efectos visuales
class LinePainter extends CustomPainter {
  final Offset p1;
  final Offset p2;
  final bool isPermanent;

  LinePainter(this.p1, this.p2, {this.isPermanent = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (p1 != Offset.zero && p2 != Offset.zero) {
      final distance = (p2 - p1).distance;
      final center = (p1 + p2) / 2;
      
      if (isPermanent) {
        // Línea permanente con efecto neón
        final paintGlow = Paint()
          ..color = Color(0xFF00FF88).withOpacity(0.4)
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
        
        final paintWhite = Paint()
          ..color = Colors.white
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round;
        
        final paintNeon = Paint()
          ..color = Color(0xFF00FF88)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round;
        
        canvas.drawLine(p1, p2, paintGlow);
        canvas.drawLine(p1, p2, paintWhite);
        canvas.drawLine(p1, p2, paintNeon);
        
        // Añadir efecto de partículas en los extremos
        final endPaint = Paint()
          ..color = Color(0xFF00FF88)
          ..style = PaintingStyle.fill;
        
        canvas.drawCircle(p1, 4, endPaint);
        canvas.drawCircle(p2, 4, endPaint);
        
      } else {
        // Línea temporal con efecto de dibujo animado
        final progress = math.min(1.0, distance / 200);
        final animatedP2 = Offset.lerp(p1, p2, progress)!;
        
        final paintTemporary = Paint()
          ..color = Colors.white.withOpacity(0.8)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        
        final paintGlowTemporary = Paint()
          ..color = Color(0xFF00FF88).withOpacity(0.3)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
        
        canvas.drawLine(p1, animatedP2, paintGlowTemporary);
        canvas.drawLine(p1, animatedP2, paintTemporary);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}