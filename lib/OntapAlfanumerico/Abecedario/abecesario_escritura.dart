import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AbecedarioEscritura extends StatefulWidget {
  @override
  _AbecedarioEscrituraState createState() => _AbecedarioEscrituraState();
}

class _AbecedarioEscrituraState extends State<AbecedarioEscritura>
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

  int currentLetterIndex = 0;
  bool isUpperCase = true;

  final List<String> letrasMayusculas = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'Ñ', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'
  ];
  
  final List<String> letrasMinusculas = [
    'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm',
    'n', 'ñ', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z'
  ];
  
  final List<Color> coloresLetras = [
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
    Colors.redAccent,
    Colors.pinkAccent,
    Colors.purpleAccent,
    Colors.indigoAccent,
    Colors.cyanAccent,
    Colors.tealAccent,
    Colors.greenAccent,
    Colors.limeAccent,
  ];

  List<Offset?> points = <Offset?>[];
  GlobalKey _paintKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    initTts();
    initAnimations();
    _speakCurrentLetter();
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

  String get currentLetter {
    return isUpperCase
        ? letrasMayusculas[currentLetterIndex]
        : letrasMinusculas[currentLetterIndex];
  }

  void _speakCurrentLetter() async {
    String letterType = isUpperCase ? "mayúscula" : "minúscula";
    String letter = currentLetter;
    await flutterTts.speak("$letter $letterType");
  }

  void _toggleCase() {
    setState(() {
      isUpperCase = !isUpperCase;
      points.clear();
    });

    _toggleController.forward().then((_) {
      _toggleController.reverse();
    });

    _animateLetterChange();
    _speakCurrentLetter();
  }

  void _nextLetter() {
    setState(() {
      currentLetterIndex = (currentLetterIndex + 1) % letrasMayusculas.length;
      points.clear();
    });
    _animateLetterChange();
    _speakCurrentLetter();
  }

  void _previousLetter() {
    setState(() {
      currentLetterIndex =
          (currentLetterIndex - 1 + letrasMayusculas.length) % letrasMayusculas.length;
      points.clear();
    });
    _animateLetterChange();
    _speakCurrentLetter();
  }

  void _animateLetterChange() {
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
              Colors.purple.shade200,
              Colors.indigo.shade200,
              Colors.blue.shade200,
              Colors.cyan.shade200,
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
                  SizedBox(height: 20),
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
                            SizedBox(width: 20),
                            Expanded(
                              flex: 3,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildCaseToggle(),
                                  SizedBox(height: 20),
                                  _buildLetterNavigator(),
                                  SizedBox(height: 20),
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
              child: Text(
                'Practica el Abecedario',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade700,
                  fontFamily: 'CenturyGothic',
                ),
              ),
            ),
            GestureDetector(
              onTap: _speakCurrentLetter,
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.volume_up,
                  color: Colors.indigo.shade700,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaseToggle() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: _toggleCase,
        child: AnimatedBuilder(
          animation: _toggleAnimation,
          builder: (context, child) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isUpperCase
                      ? [Colors.blue.shade400, Colors.blue.shade600]
                      : [Colors.teal.shade400, Colors.teal.shade600],
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: (isUpperCase ? Colors.blue : Colors.teal)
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
                    isUpperCase ? Icons.text_fields : Icons.font_download,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    isUpperCase ? 'MAYÚSCULAS' : 'minúsculas',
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
                      isUpperCase ? 'ABC' : 'abc',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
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

  Widget _buildLetterNavigator() {
    Color currentColor = coloresLetras[currentLetterIndex];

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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: _previousLetter,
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
                  currentLetter,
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
              onTap: _nextLetter,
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
                      currentLetter,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: coloresLetras[currentLetterIndex].withOpacity(0.1),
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
                      color: isUpperCase
                          ? Colors.blue.withOpacity(0.8)
                          : Colors.teal.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      isUpperCase ? 'ABC' : 'abc',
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
                      color: coloresLetras[currentLetterIndex],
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
                    size: 24,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Borrar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'CenturyGothic',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 15),
        Expanded(
          child: GestureDetector(
            onTap: () {
              _speakCurrentLetter();
              String encouragement = isUpperCase
                  ? "¡Excelente! Escribiste la letra mayúscula"
                  : "¡Muy bien! Escribiste la letra minúscula";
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
                      fontSize: 18,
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



// import 'package:flutter/material.dart';
// import 'dart:ui';
// import 'dart:math' as math;

// // Punto de entrada de la aplicación
// class AbecedarioEscritura extends StatelessWidget {
//   const AbecedarioEscritura({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Trazado del Abecedario Playskool',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//         fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//       ),
//       home: const AbecedarioEscritura(),
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }

// class LetterTracing extends StatefulWidget {
//   final String letter;
//   final TextStyle textStyle;
//   final double coloredStrokeWidth;
//   final double strokeWidth;
//   final Color color;
//   final BlendMode blendMode;
//   final StrokeCap strokeCap;
//   final VoidCallback? onColored;
//   final double strokeLengthThreshold;
//   final TextDirection textDirection;
//   final List<Offset> points;
//   final double guideLetterOffset; // Offset para la letra guía (inferior)
//   final double tracingLayerOffset; // Offset para la capa de trazado (superior)

//   const LetterTracing({
//     super.key,
//     required this.points,
//     required this.letter,
//     this.textStyle = const TextStyle(
//       fontSize: 20,
//       fontWeight: FontWeight.bold,
//       color: Colors.grey,
//       fontFamily: 'SmaryTrace',
//     ),
//     this.coloredStrokeWidth = 25,
//     this.strokeWidth = 10,
//     this.color = const Color.fromARGB(255, 12, 19, 229),
//     this.blendMode = BlendMode.overlay,
//     this.strokeCap = StrokeCap.round,
//     this.onColored,
//     this.strokeLengthThreshold = 2.0,
//     this.textDirection = TextDirection.ltr,
//     this.guideLetterOffset = 0.0, // Letra guía se queda en su lugar
//     this.tracingLayerOffset = 0.0, // Capa de trazado se mueve
//   });

//   @override
//   State<LetterTracing> createState() => _LetterTracingState();
// }

// class _LetterTracingState extends State<LetterTracing> {
//   late Size _textSize;
//   late GlobalKey _containerKey;

//   @override
//   void initState() {
//     super.initState();
//     _containerKey = GlobalKey();
//   }
// @override
// Widget build(BuildContext context) {
//   _textSize = _getTextSize(widget.letter, widget.textStyle);
//   final maxOffset = math.max(
//     widget.guideLetterOffset,
//     widget.tracingLayerOffset,
//   );
//   final containerWidth = _textSize.width + widget.coloredStrokeWidth + 40; // Añadir más margen
//   final containerHeight = _textSize.height + widget.coloredStrokeWidth + maxOffset + 40; // Añadir más margen

//   return Container(
//     key: _containerKey,
//     decoration: BoxDecoration(
//       color: const Color.fromARGB(255, 240, 242, 240),
//       borderRadius: BorderRadius.circular(20),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.blue.withOpacity(0.3),
//           blurRadius: 10,
//           offset: const Offset(0, 5),
//         ),
//       ],
//     ),
//     alignment: Alignment.center,
//     width: containerWidth,
//     height: containerHeight,
//     child: Stack(
//       alignment: Alignment.center, // Centrar el contenido del Stack
//       children: [
//         // Capa inferior (letra guía) - centrada
//         Positioned(
//           top: (containerHeight - _textSize.height) / 2 + widget.guideLetterOffset - maxOffset / 2,
//           left: (containerWidth - _textSize.width) / 2,
//           child: Text(
//             widget.letter,
//             style: widget.textStyle.copyWith(
//               foreground: Paint()
//                 ..color = Colors.green
//                 ..style = PaintingStyle.stroke
//                 ..strokeWidth = widget.strokeWidth,
//             ),
//           ),
//         ),
//         // Capa superior (área de trazado) - centrada con offset
//         Positioned(
//           top: (containerHeight - _textSize.height) / 2 + widget.tracingLayerOffset - maxOffset / 2,
//           left: (containerWidth - _textSize.width) / 2,
//           child: GestureDetector(
//             onPanStart: (details) => _addPoint(details.localPosition),
//             onPanUpdate: (details) => _addPoint(details.localPosition),
//             onPanEnd: (details) => _onPanEnd(),
//             child: CustomPaint(
//               size: _textSize,
//               painter: _LetterPainter(
//                 textStyle: widget.textStyle,
//                 letter: widget.letter,
//                 points: widget.points,
//                 color: widget.color,
//                 strokeWidth: widget.coloredStrokeWidth,
//                 blendMode: widget.blendMode,
//                 strokeCap: widget.strokeCap,
//                 textDirection: widget.textDirection,
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

//   void _addPoint(Offset localPosition) {
//     setState(() {
//       widget.points.add(
//         Offset(
//           localPosition.dx.clamp(0, _textSize.width),
//           localPosition.dy.clamp(0, _textSize.height),
//         ),
//       );
//     });
//   }

//   void _onPanEnd() {
//     _checkPixelsForCompletion();
//   }

//   Size _getTextSize(String letter, TextStyle style) {
//     final textPainter = TextPainter(
//       text: TextSpan(text: letter, style: style),
//       textDirection: TextDirection.ltr,
//     )..layout();
//     return textPainter.size;
//   }

//   void _checkPixelsForCompletion() async {
//     final greyColor = widget.textStyle.color;
//     final RenderBox renderBox =
//         _containerKey.currentContext!.findRenderObject() as RenderBox;
//     final size = renderBox.size;
//     final width = size.width.toInt();
//     final height = size.height.toInt();

//     bool isAllColored = true;

//     final pictureRecorder = PictureRecorder();
//     final tempCanvas = Canvas(
//       pictureRecorder,
//       Rect.fromPoints(
//         const Offset(0, 0),
//         Offset(width.toDouble(), height.toDouble()),
//       ),
//     );

//     _LetterPainter(
//       textStyle: widget.textStyle,
//       letter: widget.letter,
//       points: widget.points,
//       color: widget.color,
//       strokeWidth: widget.coloredStrokeWidth,
//       blendMode: widget.blendMode,
//       strokeCap: widget.strokeCap,
//       textDirection: widget.textDirection,
//     ).paint(tempCanvas, size);

//     final picture = pictureRecorder.endRecording();
//     final img = await picture.toImage(width, height);

//     img.toByteData(format: ImageByteFormat.rawRgba).then((byteData) {
//       final pixels = byteData!.buffer.asUint8List();
//       for (int i = 0; i < pixels.length; i += 4) {
//         int r = pixels[i];
//         int g = pixels[i + 1];
//         int b = pixels[i + 2];
//         int a = pixels[i + 3];

//         if (r == _floatToInt8(greyColor!.r) &&
//             g == _floatToInt8(greyColor.g) &&
//             b == _floatToInt8(greyColor.b) &&
//             a > 0) {
//           isAllColored = false;
//           break;
//         }
//       }

//       if (isAllColored && widget.onColored != null) {
//         widget.onColored!();
//       }
//     });
//   }

//   int _floatToInt8(double x) {
//     return (x * 255.0).round() & 0xff;
//   }
// }

// class _LetterPainter extends CustomPainter {
//   final String letter;
//   final TextStyle textStyle;
//   final List<Offset> points;
//   final Color color;
//   final double strokeWidth;
//   final BlendMode blendMode;
//   final StrokeCap strokeCap;
//   final TextDirection textDirection;

//   _LetterPainter({
//     required this.letter,
//     required this.textStyle,
//     required this.points,
//     required this.color,
//     required this.strokeWidth,
//     required this.blendMode,
//     required this.strokeCap,
//     required this.textDirection,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     _drawLetter(canvas);
//     _drawPoints(canvas);
//   }

//   void _drawLetter(Canvas canvas) {
//     final textPainter = TextPainter(
//       text: TextSpan(text: letter, style: textStyle),
//       textDirection: textDirection,
//     )..layout();
//     textPainter.paint(canvas, Offset.zero);
//   }

//   void _drawPoints(Canvas canvas) {
//     final paint = Paint()
//       ..color = color
//       ..blendMode = blendMode
//       ..strokeWidth = strokeWidth
//       ..strokeCap = strokeCap;

//     canvas.drawPoints(PointMode.points, points, paint);
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }

// // Widget de Confeti
// class ConfettiWidget extends StatefulWidget {
//   final bool show;
//   final VoidCallback? onAnimationComplete;

//   const ConfettiWidget({
//     super.key,
//     required this.show,
//     this.onAnimationComplete,
//   });

//   @override
//   State<ConfettiWidget> createState() => _ConfettiWidgetState();
// }

// class _ConfettiWidgetState extends State<ConfettiWidget>
//     with TickerProviderStateMixin {
//   late AnimationController _animationController;
//   late List<ConfettiParticle> _particles;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(seconds: 3),
//       vsync: this,
//     );

//     _particles = List.generate(50, (index) => ConfettiParticle());

//     _animationController.addStatusListener((status) {
//       if (status == AnimationStatus.completed) {
//         if (widget.onAnimationComplete != null) {
//           widget.onAnimationComplete!();
//         }
//       }
//     });
//   }

//   @override
//   void didUpdateWidget(ConfettiWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.show && !oldWidget.show) {
//       _animationController.reset();
//       _animationController.forward();
//     }
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!widget.show) return const SizedBox.shrink();

//     return AnimatedBuilder(
//       animation: _animationController,
//       builder: (context, child) {
//         return CustomPaint(
//           painter: ConfettiPainter(
//             particles: _particles,
//             progress: _animationController.value,
//           ),
//           size: MediaQuery.of(context).size,
//         );
//       },
//     );
//   }
// }

// class ConfettiParticle {
//   late double x;
//   late double y;
//   late double speedX;
//   late double speedY;
//   late double rotation;
//   late double rotationSpeed;
//   late Color color;
//   late double size;

//   ConfettiParticle() {
//     final random = math.Random();
//     x = random.nextDouble();
//     y = -0.1;
//     speedX = (random.nextDouble() - 0.5) * 0.5;
//     speedY = random.nextDouble() * 0.3 + 0.2;
//     rotation = random.nextDouble() * 2 * math.pi;
//     rotationSpeed = (random.nextDouble() - 0.5) * 0.3;
//     size = random.nextDouble() * 8 + 4;

//     final colors = [
//       Colors.red,
//       Colors.blue,
//       Colors.yellow,
//       Colors.green,
//       Colors.purple,
//       Colors.orange,
//       Colors.pink,
//       Colors.cyan,
//     ];
//     color = colors[random.nextInt(colors.length)];
//   }
// }

// class ConfettiPainter extends CustomPainter {
//   final List<ConfettiParticle> particles;
//   final double progress;

//   ConfettiPainter({required this.particles, required this.progress});

//   @override
//   void paint(Canvas canvas, Size size) {
//     for (final particle in particles) {
//       final paint = Paint()..color = particle.color;

//       final x = (particle.x + particle.speedX * progress) * size.width;
//       final y = (particle.y + particle.speedY * progress) * size.height;

//       if (y > size.height) continue;

//       canvas.save();
//       canvas.translate(x, y);
//       canvas.rotate(particle.rotation + particle.rotationSpeed * progress * 10);

//       canvas.drawRRect(
//         RRect.fromRectAndRadius(
//           Rect.fromCenter(
//             center: Offset.zero,
//             width: particle.size,
//             height: particle.size,
//           ),
//           Radius.circular(particle.size / 4),
//         ),
//         paint,
//       );

//       canvas.restore();
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }

// // Clase principal de la aplicación del abecedario estilo Playskool
// class AbecedarioEscritura extends StatefulWidget {
//   const AbecedarioEscritura({super.key});

//   @override
//   State<AbecedarioEscritura> createState() => _AbecedarioEscrituraState();
// }

// class _AbecedarioEscrituraState extends State<AbecedarioEscritura>
//     with TickerProviderStateMixin {
//   int currentLetterIndex = 0;
//   bool isUppercase =
//       true; // Nueva variable para controlar mayúsculas/minúsculas

//   // Alfabetos separados para mayúsculas y minúsculas
//   final List<String> uppercaseAlphabet = [
//     'A',
//     'B',
//     'C',
//     'D',
//     'E',
//     'F',
//     'G',
//     'H',
//     'I',
//     'J',
//     'K',
//     'L',
//     'M',
//     'N',
//     'O',
//     'P',
//     'Q',
//     'R',
//     'S',
//     'T',
//     'U',
//     'V',
//     'W',
//     'X',
//     'Y',
//     'Z',
//   ];

//   final List<String> lowercaseAlphabet = [
//     'a',
//     'b',
//     'c',
//     'd',
//     'e',
//     'f',
//     'g',
//     'h',
//     'i',
//     'j',
//     'k',
//     'l',
//     'm',
//     'n',
//     'o',
//     'p',
//     'q',
//     'r',
//     's',
//     't',
//     'u',
//     'v',
//     'w',
//     'x',
//     'y',
//     'z',
//   ];

//   // Puntos separados para mayúsculas y minúsculas
//   Map<String, List<Offset>> uppercasePoints = {};
//   Map<String, List<Offset>> lowercasePoints = {};
//   Set<String> completedUppercase = {};
//   Set<String> completedLowercase = {};
//   bool showConfetti = false;

//   late AnimationController _bounceController;
//   late Animation<double> _bounceAnimation;

//   // Colores estilo Playskool
//   final List<Color> playskoolColors = [
//     const Color(0xFFFF6B6B), // Rojo coral
//     const Color(0xFF4ECDC4), // Turquesa
//     const Color(0xFF45B7D1), // Azul cielo
//     const Color(0xFF96CEB4), // Verde menta
//     const Color(0xFFFECA57), // Amarillo dorado
//     const Color(0xFFFF9FF3), // Rosa chicle
//     const Color(0xFF54A0FF), // Azul brillante
//     const Color(0xFF5F27CD), // Morado
//   ];

//   // Getters para obtener el alfabeto y puntos actuales
//   List<String> get currentAlphabet =>
//       isUppercase ? uppercaseAlphabet : lowercaseAlphabet;
//   Map<String, List<Offset>> get currentPoints =>
//       isUppercase ? uppercasePoints : lowercasePoints;
//   Set<String> get currentCompleted =>
//       isUppercase ? completedUppercase : completedLowercase;

//   @override
//   void initState() {
//     super.initState();

//     _bounceController = AnimationController(
//       duration: const Duration(milliseconds: 200),
//       vsync: this,
//     );

//     _bounceAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
//       CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
//     );

//     // Inicializar puntos vacíos para cada letra en mayúsculas y minúsculas
//     for (String letter in uppercaseAlphabet) {
//       uppercasePoints[letter] = [];
//     }
//     for (String letter in lowercaseAlphabet) {
//       lowercasePoints[letter] = [];
//     }
//   }

//   @override
//   void dispose() {
//     _bounceController.dispose();
//     super.dispose();
//   }

//   void _onLetterCompleted() {
//     setState(() {
//       if (isUppercase) {
//         completedUppercase.add(uppercaseAlphabet[currentLetterIndex]);
//       } else {
//         completedLowercase.add(lowercaseAlphabet[currentLetterIndex]);
//       }
//       showConfetti = true;
//     });

//     _bounceController.forward().then((_) {
//       _bounceController.reverse();
//     });

//     // Mostrar mensaje de felicitación después de un breve delay para el confeti
//     Future.delayed(const Duration(milliseconds: 500), () {
//       _showCompletionDialog();
//     });
//   }

//   void _hideConfetti() {
//     setState(() {
//       showConfetti = false;
//     });
//   }

//   void _showCompletionDialog() {
//     String currentLetter = currentAlphabet[currentLetterIndex];
//     String caseType = isUppercase ? 'mayúscula' : 'minúscula';

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(25),
//           ),
//           backgroundColor: const Color(0xFFFFF9E6),
//           title: Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color:
//                   playskoolColors[currentLetterIndex % playskoolColors.length],
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: const Text(
//               '🌟 ¡INCREÍBLE! 🌟',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 '¡Has trazado la letra $caseType\n$currentLetter\ncorrectamente!',
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF2C3E50),
//                   height: 1.4,
//                   fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 20),
//               Container(
//                 width: 80,
//                 height: 80,
//                 decoration: BoxDecoration(
//                   color: Colors.yellow.shade300,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.orange.withOpacity(0.3),
//                       blurRadius: 10,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: const Center(
//                   child: Text('⭐', style: TextStyle(fontSize: 40)),
//                 ),
//               ),
//             ],
//           ),
//           actions: <Widget>[
//             Container(
//               width: double.infinity,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF27AE60),
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 15),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                   elevation: 5,
//                 ),
//                 child: const Text(
//                   '¡Siguiente Letra!',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//                   ),
//                 ),
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                   _nextLetter();
//                 },
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _nextLetter() {
//     if (currentLetterIndex < currentAlphabet.length - 1) {
//       setState(() {
//         currentLetterIndex++;
//       });
//     } else {
//       _showFinalDialog();
//     }
//   }

//   void _previousLetter() {
//     if (currentLetterIndex > 0) {
//       setState(() {
//         currentLetterIndex--;
//       });
//     }
//   }

//   void _toggleCase() {
//     setState(() {
//       isUppercase = !isUppercase;
//       currentLetterIndex = 0; // Reiniciar al cambiar de modo
//     });
//   }

//   void _showFinalDialog() {
//     String caseType = isUppercase ? 'mayúsculas' : 'minúsculas';

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(25),
//           ),
//           backgroundColor: const Color(0xFFF8F9FA),
//           title: Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.purple.shade400, Colors.pink.shade400],
//               ),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: const Text(
//               '🎉 ¡CAMPEÓN DEL ABECEDARIO! 🎉',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//                 fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 '¡Has completado todas las\nletras $caseType del abecedario!\n\n¡Eres un súper estudiante!',
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF2C3E50),
//                   height: 1.5,
//                   fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 20),
//               const Text('🏆🌟🎊', style: TextStyle(fontSize: 50)),
//             ],
//           ),
//           actions: <Widget>[
//             Container(
//               width: double.infinity,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF9B59B6),
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 15),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                   elevation: 5,
//                 ),
//                 child: const Text(
//                   '¡Jugar de Nuevo!',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//                   ),
//                 ),
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                   _resetProgress();
//                 },
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _resetProgress() {
//     setState(() {
//       currentLetterIndex = 0;
//       completedUppercase.clear();
//       completedLowercase.clear();
//       showConfetti = false;

//       for (String letter in uppercaseAlphabet) {
//         uppercasePoints[letter] = [];
//       }
//       for (String letter in lowercaseAlphabet) {
//         lowercasePoints[letter] = [];
//       }
//     });
//   }

//   void _clearCurrentLetter() {
//     setState(() {
//       String currentLetter = currentAlphabet[currentLetterIndex];
//       currentPoints[currentLetter] = [];

//       if (isUppercase) {
//         completedUppercase.remove(currentLetter);
//       } else {
//         completedLowercase.remove(currentLetter);
//       }
//     });
//   }

//   Widget _buildPlayskoolButton({
//     required String text,
//     required VoidCallback? onPressed,
//     required Color color,
//     IconData? icon,
//   }) {
//     return Container(
//       height: 55,
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: color,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           elevation: 8,
//           shadowColor: color.withOpacity(0.5),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             if (icon != null) ...[
//               Icon(icon, size: 24),
//               const SizedBox(width: 8),
//             ],
//             Text(
//               text,
//               style: const TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     String currentLetter = currentAlphabet[currentLetterIndex];
//     Color currentColor =
//         playskoolColors[currentLetterIndex % playskoolColors.length];

//     return Scaffold(
//       body: Stack(
//         children: [
//           // Fondo colorido estilo Playskool
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   currentColor.withOpacity(0.1),
//                   Colors.white,
//                   currentColor.withOpacity(0.05),
//                 ],
//               ),
//             ),
//             child: Column(
//               children: [
//                 // Indicador de progreso estilo Playskool
//                 Container(
//                   margin: const EdgeInsets.all(10),
//                   padding: const EdgeInsets.all(0),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(25),
//                     boxShadow: [
//                       BoxShadow(
//                         color: currentColor.withOpacity(0.2),
//                         blurRadius: 15,
//                         offset: const Offset(0, 5),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     children: [
//                       // Botón para cambiar entre mayúsculas y minúsculas
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             margin: const EdgeInsets.only(bottom: 15),
//                             child: ElevatedButton.icon(
//                               onPressed: _toggleCase,
//                               icon: Icon(
//                                 isUppercase
//                                     ? Icons.keyboard_arrow_down
//                                     : Icons.keyboard_arrow_up,
//                               ),
//                               label: Text(
//                                 isUppercase
//                                     ? 'Cambiar a minúsculas'
//                                     : 'Cambiar a MAYÚSCULAS',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontFamily:
//                                       'SmaryTrace', // Cambiado a SmaryTrace
//                                 ),
//                               ),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: isUppercase
//                                     ? const Color(0xFFE67E22)
//                                     : const Color(0xFF8E44AD),
//                                 foregroundColor: Colors.white,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 20,
//                                   vertical: 12,
//                                 ),
//                               ),
//                             ),
//                           ),

//                           Text(
//                             isUppercase ? '⭐ LETRA ' : '⭐ letra ',
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 6,
//                             ),
//                             decoration: BoxDecoration(
//                               color: currentColor,
//                               borderRadius: BorderRadius.circular(15),
//                             ),
//                             child: Text(
//                               '${currentLetterIndex + 1}',
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                                 fontFamily:
//                                     'SmaryTrace', // Cambiado a SmaryTrace
//                               ),
//                             ),
//                           ),
//                           const Text(
//                             ' de 26 ⭐',
//                             style: TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 15),
//                       Container(
//                         height: 12,
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade200,
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         child: LinearProgressIndicator(
//                           value:
//                               (currentLetterIndex + 1) / currentAlphabet.length,
//                           backgroundColor: Colors.transparent,
//                           valueColor: AlwaysStoppedAnimation<Color>(
//                             currentColor,
//                           ),
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                       ),
//                       const SizedBox(height: 15),
//                       // Letras completadas en círculos coloridos
//                       Wrap(
//                         spacing: 6,
//                         runSpacing: 6,
//                         children: currentAlphabet.map((letter) {
//                           bool isCompleted = currentCompleted.contains(letter);
//                           bool isCurrent = letter == currentLetter;

//                           return Container(
//                             width: 35,
//                             height: 35,
//                             decoration: BoxDecoration(
//                               color: isCompleted
//                                   ? const Color(0xFF27AE60)
//                                   : isCurrent
//                                   ? currentColor
//                                   : Colors.grey.shade300,
//                               borderRadius: BorderRadius.circular(17.5),
//                               boxShadow: isCompleted || isCurrent
//                                   ? [
//                                       BoxShadow(
//                                         color:
//                                             (isCompleted
//                                                     ? const Color(0xFF27AE60)
//                                                     : currentColor)
//                                                 .withOpacity(0.4),
//                                         blurRadius: 8,
//                                         offset: const Offset(0, 2),
//                                       ),
//                                     ]
//                                   : [],
//                             ),
//                             child: Center(
//                               child: Text(
//                                 letter,
//                                 style: TextStyle(
//                                   color: (isCompleted || isCurrent)
//                                       ? Colors.white
//                                       : Colors.grey.shade600,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                   fontFamily:
//                                       'SmaryTrace', // Cambiado a SmaryTrace
//                                 ),
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Área de trazado
//                 Expanded(
//                   child: Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 30,
//                             vertical: 15,
//                           ),
//                           decoration: BoxDecoration(
//                             color: currentColor,
//                             borderRadius: BorderRadius.circular(25),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: currentColor.withOpacity(0.4),
//                                 blurRadius: 10,
//                                 offset: const Offset(0, 5),
//                               ),
//                             ],
//                           ),
//                           child: Text(
//                             isUppercase
//                                 ? '✏️ Traza la LETRA: $currentLetter ✏️'
//                                 : '✏️ Traza la letra: $currentLetter ✏️',
//                             style: const TextStyle(
//                               fontSize: 12,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                               fontFamily: 'SmaryTrace', // Cambiado a SmaryTrace
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 20),
//                         ScaleTransition(
//                           scale: _bounceAnimation,
//                           child: LetterTracing(
//                             letter: currentLetter,
//                             points: currentPoints[currentLetter]!,
//                             textStyle: TextStyle(
//                               fontSize: 220,
//                               //fontWeight: FontWeight.bold,
//                               color: Colors.grey.shade300,
//                               fontFamily: 'SmaryTrace',
//                             ),
//                             coloredStrokeWidth: 35,
//                             strokeWidth: 12,
//                             onColored: _onLetterCompleted,
//                             guideLetterOffset:
//                                 0.0, // Letra guía se queda en su lugar (0px)
//                             tracingLayerOffset:
//                                 48.0, // Capa de trazado se mueve 20px abajo
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 // Controles estilo Playskool
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       Expanded(
//                         child: _buildPlayskoolButton(
//                           text: '◀',
//                           onPressed: currentLetterIndex > 0
//                               ? _previousLetter
//                               : null,
//                           color:  Colors.green,
//                          // icon: Icons.arrow_back,
//                         ),
//                       ),
//                       const SizedBox(width: 15),
//                       Expanded(
//                         child: _buildPlayskoolButton(
//                           text: '🧽',
//                           onPressed: _clearCurrentLetter,
//                           color: const Color(0xFFE74C3C),
//                           icon: Icons.refresh,
//                         ),
//                       ),
//                       const SizedBox(width: 15),
//                       Expanded(
//                         child: _buildPlayskoolButton(
//                           text: '▶',
//                           onPressed:
//                               currentLetterIndex < currentAlphabet.length - 1
//                               ? _nextLetter
//                               : null,
//                           color:  Colors.green,
//                          // icon: Icons.arrow_forward,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Widget de confeti
//           ConfettiWidget(
//             show: showConfetti,
//             onAnimationComplete: _hideConfetti,
//           ),
//         ],
//       ),
//     );
//   }
// }
