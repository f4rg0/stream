import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'package:audioplayers/audioplayers.dart';

class Prueba_1P extends StatefulWidget {
  const Prueba_1P({super.key});

  @override
  State<Prueba_1P> createState() => _Prueba_1PState();
}

class _Prueba_1PState extends State<Prueba_1P> with TickerProviderStateMixin {
  final FlutterTts flutterTts = FlutterTts();
  late AnimationController _animationController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  int currentQuestionIndex = 0;
  String? selectedAnswer;
  bool showFeedback = false;
  bool isCorrect = false;
  int score = 0;

  final List<Question> questions = [
    Question(letter: 'A', options: ['A', 'B', 'C', 'D'], correctAnswer: 'A'),
    Question(letter: 'B', options: ['A', 'B', 'C', 'D'], correctAnswer: 'B'),
    Question(letter: 'C', options: ['A', 'B', 'C', 'D'], correctAnswer: 'C'),
    Question(letter: 'D', options: ['A', 'B', 'C', 'D'], correctAnswer: 'D'),
    Question(letter: 'E', options: ['E', 'F', 'G', 'H'], correctAnswer: 'E'),
    Question(letter: 'F', options: ['E', 'F', 'G', 'H'], correctAnswer: 'F'),
    Question(letter: 'G', options: ['E', 'F', 'G', 'H'], correctAnswer: 'G'),
    Question(letter: 'H', options: ['E', 'F', 'G', 'H'], correctAnswer: 'H'),
    Question(letter: 'I', options: ['I', 'J', 'K', 'L'], correctAnswer: 'I'),
    Question(letter: 'J', options: ['I', 'J', 'K', 'L'], correctAnswer: 'J'),
    Question(letter: 'K', options: ['I', 'J', 'K', 'L'], correctAnswer: 'K'),
    Question(letter: 'L', options: ['I', 'J', 'K', 'L'], correctAnswer: 'L'),
    Question(letter: 'M', options: ['M', 'N', 'Ñ', 'O'], correctAnswer: 'M'),
    Question(letter: 'N', options: ['M', 'N', 'Ñ', 'O'], correctAnswer: 'N'),
    Question(letter: 'Ñ', options: ['M', 'N', 'Ñ', 'O'], correctAnswer: 'Ñ'),
    Question(letter: 'O', options: ['M', 'N', 'Ñ', 'O'], correctAnswer: 'O'),
    Question(letter: 'P', options: ['P', 'Q', 'R', 'S'], correctAnswer: 'P'),
    Question(letter: 'Q', options: ['P', 'Q', 'R', 'S'], correctAnswer: 'Q'),
    Question(letter: 'R', options: ['P', 'Q', 'R', 'S'], correctAnswer: 'R'),
    Question(letter: 'S', options: ['P', 'Q', 'R', 'S'], correctAnswer: 'S'),
    Question(letter: 'T', options: ['T', 'U', 'V', 'W'], correctAnswer: 'T'),
    Question(letter: 'U', options: ['T', 'U', 'V', 'W'], correctAnswer: 'U'),
    Question(letter: 'V', options: ['T', 'U', 'V', 'W'], correctAnswer: 'V'),
    Question(letter: 'W', options: ['T', 'U', 'V', 'W'], correctAnswer: 'W'),
    Question(letter: 'X', options: ['X', 'Y', 'Z', 'A'], correctAnswer: 'X'),
    Question(letter: 'Y', options: ['X', 'Y', 'Z', 'A'], correctAnswer: 'Y'),
    Question(letter: 'Z', options: ['X', 'Y', 'Z', 'A'], correctAnswer: 'Z'),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _initTts();
    _speakQuestion();
  }

  @override
  void dispose() {
    _animationController.dispose();
    flutterTts.stop();
    super.dispose();
  }

  Future<void> _initTts() async {
    await flutterTts.setLanguage("es-ES");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setPitch(1.0);
    await flutterTts.setVolume(1.0);

    flutterTts.setStartHandler(() {
      _animationController.repeat();
    });

    flutterTts.setCompletionHandler(() {
      _animationController.stop();
    });
  }

  Future<void> _speakQuestion() async {
    String text = "Presiona la letra ${questions[currentQuestionIndex].letter}";
    await flutterTts.speak(text);
  }

  void _checkAnswer(String answer) {
    setState(() {
      selectedAnswer = answer;
      showFeedback = true;
      isCorrect = answer == questions[currentQuestionIndex].correctAnswer;
      if (isCorrect) {
        score++;
        _audioPlayer.play(AssetSource('sounds/burbujas.mp3'));
      } else {
        _audioPlayer.play(AssetSource('sounds/error.mp3'));
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          showFeedback = false;
          selectedAnswer = null;

          if (isCorrect) {
            if (currentQuestionIndex < questions.length - 1) {
              currentQuestionIndex++;
              _speakQuestion();
            } else {
              currentQuestionIndex = 0;
              score = 0;
              _speakQuestion();
            }
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Container(
          color: const Color.fromARGB(255, 248, 251, 249),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // CONTAINER 1: Header con información de la pregunta
                _buildHeaderContainer(currentQuestion),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // CONTAINER 2: Avatar con animación y botón de audio
                    _buildAvatarContainer(),

                    const SizedBox(width: 50),

                    // Panel derecho con opciones
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // CONTAINER 3: Grid de opciones de respuesta
                        _buildOptionsContainer(currentQuestion),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // CONTAINER 1: Header con pregunta, progreso y puntaje
  Widget _buildHeaderContainer(Question currentQuestion) {
    return Container(
      width: 600,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1CB0F6),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1899D6).withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '¿Cuál es la letra ${currentQuestion.letter}?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Text(
            'Pregunta ${currentQuestionIndex + 1}/${questions.length}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$score',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF58CC02),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CONTAINER 2: Avatar con Lottie y botón de repetir audio
  Widget _buildAvatarContainer() {
    return Container(
      width: 250,
      height: 250,

      decoration: BoxDecoration(
        color: isCorrect ? const Color.fromARGB(255, 244, 246, 243) : const Color.fromARGB(255, 247, 194, 194),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: (isCorrect
                ? const Color(0xFF46A302)
                : const Color.fromARGB(255, 242, 4, 4)).withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Lottie principal (chica)
          Center(
            child: Lottie.asset(
              'assets/lottie/chica.json',
              controller: _animationController,
              onLoaded: (composition) {
                _animationController.duration = composition.duration;
              },
            ),
          ),
          // Botón de audio en la esquina superior derecha
          Positioned(
            top: 10,
            right: 10,
            child: GestureDetector(
              onTap: _speakQuestion,
              child: Lottie.asset(
                'assets/lottie/bocina.json',
                width: 50,
                repeat: true,
                animate: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CONTAINER 3: Grid de opciones de respuesta (2x2)
  Widget _buildOptionsContainer(Question currentQuestion) {
    Size size = MediaQuery.of(context).size;
    return Container(
      width: 320,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                width: 140,
                height: 100,
                child: DuolingoAnswerButton(
                  letter: currentQuestion.options[0],
                  isSelected: selectedAnswer == currentQuestion.options[0],
                  isCorrect: isCorrect,
                  showFeedback: showFeedback,
                  correctAnswer: currentQuestion.correctAnswer,
                  onTap: () => _checkAnswer(currentQuestion.options[0]),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                  borderWidth: size.width * 0.01,
                  elevation: 0.0,
                ),
              ),
              SizedBox(
                width: 140,
                height: 100,
                child: DuolingoAnswerButton(
                  letter: currentQuestion.options[1],
                  isSelected: selectedAnswer == currentQuestion.options[1],
                  isCorrect: isCorrect,
                  showFeedback: showFeedback,
                  correctAnswer: currentQuestion.correctAnswer,
                  onTap: () => _checkAnswer(currentQuestion.options[1]),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                  borderWidth: size.width * 0.01,
                  elevation: 0.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                width: 140,
                height: 100,
                child: DuolingoAnswerButton(
                  letter: currentQuestion.options[2],
                  isSelected: selectedAnswer == currentQuestion.options[2],
                  isCorrect: isCorrect,
                  showFeedback: showFeedback,
                  correctAnswer: currentQuestion.correctAnswer,
                  onTap: () => _checkAnswer(currentQuestion.options[2]),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                  borderWidth: size.width * 0.01,
                  elevation: 0.0,
                ),
              ),
              SizedBox(
                width: 140,
                height: 100,
                child: DuolingoAnswerButton(
                  letter: currentQuestion.options[3],
                  isSelected: selectedAnswer == currentQuestion.options[3],
                  isCorrect: isCorrect,
                  showFeedback: showFeedback,
                  correctAnswer: currentQuestion.correctAnswer,
                  onTap: () => _checkAnswer(currentQuestion.options[3]),
                  borderRadius: BorderRadius.circular(size.width * 0.03),
                  borderWidth: size.width * 0.01,
                  elevation: 0.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CONTAINER 4: Feedback de respuesta
  Widget _buildFeedbackContainer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFF58CC02) : const Color(0xFFFF4B91),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color:
                (isCorrect ? const Color(0xFF46A302) : const Color(0xFFD93670))
                    .withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCorrect ? Icons.check_circle : Icons.error,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 10),
          Text(
            isCorrect ? '¡Correcto! 🎉' : '¡Intenta de nuevo! 💪',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// Modelo de pregunta
class Question {
  final String letter;
  final List<String> options;
  final String correctAnswer;

  Question({
    required this.letter,
    required this.options,
    required this.correctAnswer,
  });
}

// Botón de respuesta estilo Duolingo
class DuolingoAnswerButton extends StatefulWidget {
  final String letter;
  final bool isSelected;
  final bool isCorrect;
  final bool showFeedback;
  final String correctAnswer;
  final VoidCallback onTap;
  final double elevation;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final double? borderWidth;

  const DuolingoAnswerButton({
    super.key,
    required this.letter,
    required this.isSelected,
    required this.isCorrect,
    required this.showFeedback,
    required this.correctAnswer,
    required this.onTap,
    this.elevation = 0.0,
    this.padding,
    this.borderRadius,
    this.borderWidth,
  });

  @override
  State<DuolingoAnswerButton> createState() => _DuolingoAnswerButtonState();
}

class _DuolingoAnswerButtonState extends State<DuolingoAnswerButton> {
  bool _isPressed = false;

  Color getButtonColor() {
    if (!widget.showFeedback) {
      return const Color(0xFFFF4B91); // Color por defecto (rosa)
    }

    if (widget.isSelected) {
      return widget.isCorrect
          ? const Color(0xFF58CC02) // Verde si es correcto
          : const Color(0xFFFF4B91); // Rojo vivo si es incorrecto
    }

    // Si no es el botón seleccionado, pero hay feedback, y es la respuesta correcta, no lo mostramos en verde
    // hasta que el usuario lo seleccione correctamente.
    return const Color(0xFFFF4B91); // Color por defecto (rosa)
  }

  Color getShadowColor() {
    if (!widget.showFeedback) {
      return const Color(0xFFD93670); // Sombra por defecto (rosa oscuro)
    }

    if (widget.isSelected) {
      return widget.isCorrect
          ? const Color(0xFF46A302) // Sombra verde si es correcto
          : const Color(0xFFD93670); // Sombra roja viva si es incorrecto
    }

    // Misma lógica que el color del botón para la sombra
    return const Color(0xFFD93670); // Sombra por defecto (rosa oscuro)
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(0, _isPressed ? 4 : 0, 0),
        child: Material(
          elevation: widget.elevation,
          color: Colors
              .transparent, // Make Material transparent to show custom shadow
          borderRadius:
              widget.borderRadius ?? BorderRadius.circular(size.width * 0.03),
          child: Container(
            decoration: BoxDecoration(
              borderRadius:
                  widget.borderRadius ??
                  BorderRadius.circular(size.width * 0.03),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  spreadRadius: 0,
                  blurRadius: 15,
                  blurStyle: BlurStyle.inner,
                  offset: Offset(size.width * 0.01, size.width * 0.02),
                ),
              ],
            ),
            child: Container(
              padding:
                  widget.padding ??
                  EdgeInsets.symmetric(
                    vertical: size.width * 0.015,
                    horizontal: size.width * 0.04,
                  ),
              decoration: BoxDecoration(
                color: getButtonColor(),
                borderRadius:
                    widget.borderRadius ??
                    BorderRadius.circular(size.width * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: getShadowColor(),
                    spreadRadius: 0,
                    blurRadius: 0,
                    offset: Offset(0, widget.borderWidth ?? size.width * 0.01),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                textStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size.width * 0.04,
                ),
                child: Center(
                  child: Text(
                    widget.letter,
                    style: const TextStyle(
                      fontSize: 55,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
