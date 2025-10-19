import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class NumerosEscritura extends StatefulWidget {
  @override
  _NumerosEscrituraState createState() => _NumerosEscrituraState();
}

class _NumerosEscrituraState extends State<NumerosEscritura>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();

  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _toggleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _toggleAnimation;

  int currentNumeroIndex = 0;
  bool isStyleOne = true; // true = estilo 1, false = estilo 2

  final List<String> numerosEstilo1 = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  final List<String> numerosEstilo2 = ['⓪', '①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨'];
  final List<String> nombresNumeros = ['cero', 'uno', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve'];
  final List<Color> coloresNumeros = [
    Colors.black,        // 0
    Colors.red,          // 1
    Colors.orange,       // 2
    Colors.amber,        // 3
    Colors.green,        // 4
    Colors.blue,         // 5
    Colors.indigo,       // 6
    Colors.purple,       // 7
    Colors.pink,         // 8
    Colors.brown,        // 9
  ];

  List<Offset?> points = <Offset?>[];
  GlobalKey _paintKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    initTts();
    initAnimations();
    _speakCurrentNumero();
  }

  void initTts() async {
    await flutterTts.setLanguage("es-MX");
    await flutterTts.setSpeechRate(0.6);
    await flutterTts.setPitch(1.3);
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

    _slideController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _toggleController = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack));

    _toggleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _toggleController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
    Future.delayed(Duration(milliseconds: 200), () {
      _scaleController.forward();
    });
    Future.delayed(Duration(milliseconds: 400), () {
      _slideController.forward();
    });
  }

  String get currentNumero {
    return isStyleOne
        ? numerosEstilo1[currentNumeroIndex]
        : numerosEstilo2[currentNumeroIndex];
  }

  String get currentNumeroNombre {
    return nombresNumeros[currentNumeroIndex];
  }

  void _speakCurrentNumero() async {
    String styleType = isStyleOne ? "normal" : "con círculo";
    String numero = numerosEstilo1[currentNumeroIndex];
    String nombre = currentNumeroNombre;
    await flutterTts.speak("Número $numero, $nombre, estilo $styleType");
  }

  void _toggleStyle() {
    setState(() {
      isStyleOne = !isStyleOne;
      points.clear();
    });

    _toggleController.forward().then((_) {
      _toggleController.reverse();
    });

    _animateNumeroChange();
    _speakCurrentNumero();
  }

  void _nextNumero() {
    setState(() {
      currentNumeroIndex = (currentNumeroIndex + 1) % numerosEstilo1.length;
      points.clear();
    });
    _animateNumeroChange();
    _speakCurrentNumero();
  }

  void _previousNumero() {
    setState(() {
      currentNumeroIndex = (currentNumeroIndex - 1 + numerosEstilo1.length) % numerosEstilo1.length;
      points.clear();
    });
    _animateNumeroChange();
    _speakCurrentNumero();
  }

  void _animateNumeroChange() {
    _scaleController.reset();
    _scaleController.forward();
  }

  void _clearDrawing() {
    setState(() {
      points.clear();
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
    _slideController.dispose();
    _toggleController.dispose();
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
              Colors.deepOrange.shade200,
              Colors.orange.shade200,
              Colors.amber.shade200,
              Colors.yellow.shade200,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildHeader(),
                  SizedBox(height: 10),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Center(
                                child: _buildDrawingArea(),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              flex: 3,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildStyleToggle(),
                                  SizedBox(height: 10),
                                  _buildNumeroNavigator(),
                                  SizedBox(height: 10),
                                  _buildControlButtons(),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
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
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.orange.shade700,
                  size: 24,
                ),
              ),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Text(
                'Escribir Números',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                  fontFamily: 'CenturyGothic',
                ),
              ),
            ),
            GestureDetector(
              onTap: _speakCurrentNumero,
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.volume_up,
                  color: Colors.orange.shade700,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStyleToggle() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: _toggleStyle,
        child: AnimatedBuilder(
          animation: _toggleAnimation,
          builder: (context, child) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isStyleOne
                      ? [Colors.orange.shade400, Colors.orange.shade600]
                      : [Colors.deepOrange.shade400, Colors.deepOrange.shade600],
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: (isStyleOne ? Colors.orange : Colors.deepOrange)
                        .withOpacity(0.4),
                    blurRadius: 10 + (_toggleAnimation.value * 5),
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isStyleOne ? Icons.filter_1 : Icons.filter_2,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    isStyleOne ? 'Estilo 1' : 'Estilo 2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'CenturyGothic',
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isStyleOne ? '123' : '①②③',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'CenturyGothic',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNumeroNavigator() {
    Color currentColor = coloresNumeros[currentNumeroIndex];

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getLighterColor(currentColor),
              _getDarkerColor(currentColor),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: currentColor.withOpacity(0.4),
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: _previousNumero,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.chevron_left,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      currentNumero,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: currentColor,
                        fontFamily: 'CenturyGothic',
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _nextNumero,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
           
          ],
        ),
      ),
    );
  }

  Widget _buildDrawingArea() {
    return SlideTransition(
      position: _slideAnimation,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Stack(
              children: [
                Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Text(
                      currentNumero,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: coloresNumeros[currentNumeroIndex].withOpacity(0.1),
                        fontFamily: 'CenturyGothic',
                        fontSize: 200,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isStyleOne
                          ? Colors.orange.withOpacity(0.8)
                          : Colors.deepOrange.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      isStyleOne ? '123' : '①②③',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'CenturyGothic',
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onPanUpdate: (details) {
                    RenderBox renderBox =
                        _paintKey.currentContext!.findRenderObject() as RenderBox;
                    Offset localPosition =
                        renderBox.globalToLocal(details.globalPosition);
                    setState(() {
                      points.add(localPosition);
                    });
                  },
                  onPanEnd: (details) {
                    setState(() {
                      points.add(null);
                    });
                  },
                  child: CustomPaint(
                    key: _paintKey,
                    painter: DrawingPainter(
                      points: points,
                      color: coloresNumeros[currentNumeroIndex],
                    ),
                    size: Size.infinite,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlButtons() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _clearDrawing,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.red.shade400,
                    Colors.red.shade600,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.4),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.clear,
                    color: Colors.white,
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Borrar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'CenturyGothic',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () {
              _speakCurrentNumero();
              String encouragement = isStyleOne
                  ? "¡Excelente! Escribiste el número ${currentNumeroNombre}"
                  : "¡Muy bien! Escribiste el número ${currentNumeroNombre} con círculo";
              Future.delayed(Duration(milliseconds: 1500), () {
                flutterTts.speak(encouragement);
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade400,
                    Colors.green.shade600,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.4),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 24,
                  ),
                  SizedBox(width: 8),
                  Text(
                    '¡Bien!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'CenturyGothic',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<Offset?> points;
  final Color color;

  DrawingPainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}