import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'prueba_quiz.dart';
import 'quiz_data.dart';

class MenuPractica extends StatefulWidget {
  const MenuPractica({super.key});

  @override
  State<MenuPractica> createState() => _MenuPracticaState();
}

class _MenuPracticaState extends State<MenuPractica> {
  bool vocalesCompleted = false;
  bool abecedarioCompleted = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      vocalesCompleted = prefs.getBool('vocales_completed') ?? false;
      abecedarioCompleted = prefs.getBool('abecedario_completed') ?? false;
    });
  }

  Future<void> _onLessonCompleted(String lessonKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${lessonKey}_completed', true);
    await _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1CB0F6),
        elevation: 0,
        title: const Text(
          'Prueba tu nivel de Experiencia',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
           
            
            // Scroll horizontal de lecciones
            SizedBox(
              height: 190,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 40),
                children: [
                  // Lección de Vocales
                  _buildLessonCard(
                    context: context,
                    title: 'Vocales',
                    icon: Icons.voice_chat,
                    color: const Color(0xFF58CC02),
                    isLocked: false,
                    isCompleted: vocalesCompleted,
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PruebaQuiz(
                            questions: QuizData.vocalesQuestions,
                            categoryTitle: 'Vocales',
                            lessonKey: 'vocales',
                          ),
                        ),
                      );
                      
                      if (result == true) {
                        await _onLessonCompleted('vocales');
                      }
                    },
                  ),
                  
                  const SizedBox(width: 30),
                  
                  // Lección de Abecedario
                  _buildLessonCard(
                    context: context,
                    title: 'Abecedario',
                    icon: Icons.abc,
                    color: const Color(0xFF1CB0F6),
                    isLocked: !vocalesCompleted,
                    isCompleted: abecedarioCompleted,
                    onTap: () async {
                      if (!vocalesCompleted) {
                        _showLockedDialog(context, 'Completa la lección de Vocales primero');
                        return;
                      }
                      
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PruebaQuiz(
                            questions: QuizData.abecedarioQuestions,
                            categoryTitle: 'Abecedario',
                            lessonKey: 'abecedario',
                          ),
                        ),
                      );
                      
                      if (result == true) {
                        await _onLessonCompleted('abecedario');
                      }
                    },
                  ),
                  
                  const SizedBox(width: 30),
                  
                  // Lección de Números
                  _buildLessonCard(
                    context: context,
                    title: 'Números',
                    icon: Icons.numbers,
                    color: const Color(0xFFFF4B91),
                    isLocked: !abecedarioCompleted,
                    isCompleted: false,
                    onTap: () async {
                      if (!abecedarioCompleted) {
                        _showLockedDialog(context, 'Completa la lección de Abecedario primero');
                        return;
                      }
                      
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PruebaQuiz(
                            questions: QuizData.numerosQuestions,
                            categoryTitle: 'Números',
                            lessonKey: 'numeros',
                          ),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(width: 40),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Indicador de deslizamiento
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_back_ios, color: Colors.grey, size: 20),
                SizedBox(width: 10),
                Text(
                  'Desliza para ver más lecciones',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(width: 10),
                Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required bool isLocked,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 300,
        height: 160,
        decoration: BoxDecoration(
          color: isLocked ? Colors.grey.shade300 : color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: isLocked 
                  ? Colors.grey.shade400 
                  : color.withOpacity(0.5),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          icon,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.grey.shade600 : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isLocked 
                        ? 'Bloqueado' 
                        : (isCompleted ? 'Completado ✓' : 'Disponible'),
                    style: TextStyle(
                      fontSize: 16,
                      color: isLocked 
                          ? const Color.fromARGB(255, 239, 4, 4) 
                          : Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            if (isLocked)
              Positioned(
                top: 15,
                right: 15,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.lock,
                    size: 30,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            if (isCompleted && !isLocked)
              Positioned(
                top: 15,
                right: 15,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 30,
                    color: Color(0xFF58CC02),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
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
              Icon(Icons.lock, color: Colors.grey.shade600, size: 30),
              const SizedBox(width: 10),
              const Text('Lección Bloqueada'),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF1CB0F6),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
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