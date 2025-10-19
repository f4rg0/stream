import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'quiz_data.dart';
import 'duolingo_button.dart';

class PruebaQuiz extends StatefulWidget {
  final List<Question> questions;
  final String categoryTitle;
  final String lessonKey;

  const PruebaQuiz({
    super.key,
    required this.questions,
    required this.categoryTitle,
    required this.lessonKey,
  });

  @override
  State<PruebaQuiz> createState() => _PruebaQuizState();
}

class _PruebaQuizState extends State<PruebaQuiz> with TickerProviderStateMixin {
  final FlutterTts flutterTts = FlutterTts();
  late AnimationController _animationController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  int currentQuestionIndex = 0;
  String? selectedAnswer;
  bool showFeedback = false;
  bool isCorrect = false;
  int score = 0;
  int totalQuestions = 0;

  @override
  void initState() {
    super.initState();
    totalQuestions = widget.questions.length;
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
    _audioPlayer.dispose();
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
    String text = "Presiona la letra ${widget.questions[currentQuestionIndex].letter}";
    await flutterTts.speak(text);
  }

  void _checkAnswer(String answer) {
    setState(() {
      selectedAnswer = answer;
      showFeedback = true;
      isCorrect = answer == widget.questions[currentQuestionIndex].correctAnswer;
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
            if (currentQuestionIndex < widget.questions.length - 1) {
              currentQuestionIndex++;
              _speakQuestion();
            } else {
              _showCompletionDialog();
            }
          }
        });
      }
    });
  }

  void _showCompletionDialog() {
    // Verificar si logró el 100%
    bool isPerfectScore = score == totalQuestions;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                isPerfectScore ? Icons.emoji_events : Icons.sentiment_satisfied,
                color: isPerfectScore ? const Color(0xFFFFD700) : const Color(0xFF1CB0F6),
                size: 35,
              ),
              const SizedBox(width: 10),
              Text(isPerfectScore ? '¡Perfecto!' : '¡Completado!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isPerfectScore 
                    ? '¡Excelente trabajo! 🎉' 
                    : '¡Buen intento!',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Puntuación: $score/$totalQuestions',
                style: TextStyle(
                  fontSize: 18,
                  color: isPerfectScore ? const Color(0xFF58CC02) : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              if (!isPerfectScore)
                const Text(
                  '⚠️ Necesitas 100% para desbloquear el siguiente nivel',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (isPerfectScore)
                const Text(
                  '✓ ¡Siguiente nivel desbloqueado!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF58CC02),
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  currentQuestionIndex = 0;
                  score = 0;
                  _speakQuestion();
                });
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF58CC02),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Reintentar',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Retornar true SOLO si logró el 100%
                Navigator.pop(context, isPerfectScore);
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF1CB0F6),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Menú',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.questions[currentQuestionIndex];

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 251, 249),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildHeaderContainer(currentQuestion),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildAvatarContainer(),
                  const SizedBox(width: 50),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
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
    );
  }

  Widget _buildHeaderContainer(Question currentQuestion) {
    return Container(
      width: 600,
      padding: const EdgeInsets.all(15),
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
          // Botón de regreso
          GestureDetector(
            onTap: () => Navigator.pop(context, false),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          
          const SizedBox(width: 15),
          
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
          
          const SizedBox(width: 15),
          
          Text(
            'Pregunta ${currentQuestionIndex + 1}/$totalQuestions',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(width: 15),
          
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

  Widget _buildAvatarContainer() {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        color: showFeedback
            ? (isCorrect
                ? const Color.fromARGB(255, 244, 246, 243)
                : const Color.fromARGB(255, 247, 194, 194))
            : const Color.fromARGB(255, 244, 246, 243),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: (showFeedback && isCorrect
                    ? const Color(0xFF46A302)
                    : showFeedback
                        ? const Color.fromARGB(255, 242, 4, 4)
                        : const Color(0xFF1CB0F6))
                .withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Lottie.asset(
              'assets/lottie/chica.json',
              controller: _animationController,
              onLoaded: (composition) {
                _animationController.duration = composition.duration;
              },
            ),
          ),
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
}