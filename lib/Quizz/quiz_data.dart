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

class QuizData {
  // Preguntas de Vocales
  static final List<Question> vocalesQuestions = [
    Question(letter: 'A', options: ['A', 'E', 'I', 'O'], correctAnswer: 'A'),
    Question(letter: 'E', options: ['A', 'E', 'I', 'O'], correctAnswer: 'E'),
    Question(letter: 'I', options: ['A', 'E', 'I', 'O'], correctAnswer: 'I'),
    Question(letter: 'O', options: ['A', 'E', 'I', 'O'], correctAnswer: 'O'),
    Question(letter: 'U', options: ['A', 'E', 'I', 'U'], correctAnswer: 'U'),
  ];

  // Preguntas de Abecedario Completo
  static final List<Question> abecedarioQuestions = [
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

  // Preguntas de Números (1-10)
  static final List<Question> numerosQuestions = [
    Question(letter: '1', options: ['1', '2', '3', '4'], correctAnswer: '1'),
    Question(letter: '2', options: ['1', '2', '3', '4'], correctAnswer: '2'),
    Question(letter: '3', options: ['1', '2', '3', '4'], correctAnswer: '3'),
    Question(letter: '4', options: ['1', '2', '3', '4'], correctAnswer: '4'),
    Question(letter: '5', options: ['5', '6', '7', '8'], correctAnswer: '5'),
    Question(letter: '6', options: ['5', '6', '7', '8'], correctAnswer: '6'),
    Question(letter: '7', options: ['5', '6', '7', '8'], correctAnswer: '7'),
    Question(letter: '8', options: ['5', '6', '7', '8'], correctAnswer: '8'),
    Question(letter: '9', options: ['7', '8', '9', '10'], correctAnswer: '9'),
    Question(letter: '10', options: ['7', '8', '9', '10'], correctAnswer: '10'),
  ];

  // Función para agregar nuevas preguntas fácilmente
  static void addCustomQuestions(String category, List<Question> newQuestions) {
    // Aquí puedes implementar lógica para agregar preguntas dinámicamente
    // Por ahora, puedes simplemente agregar a las listas existentes
  }
}