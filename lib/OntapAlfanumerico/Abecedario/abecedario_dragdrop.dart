import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';

class Abecedario_DragDrop extends StatefulWidget {
  @override
  _Abecedario_DragDropState createState() => _Abecedario_DragDropState();
}

class _Abecedario_DragDropState extends State<Abecedario_DragDrop> {
  final Map<String, List<String>> emojisPorLetra = {
    'A': ['🌳', '✈️'],            // Árbol, Avión
    'B': ['🐝', '🚲'],            // Abeja, Bicicleta
    'C': ['🌽', '🐱'],            // Elote, Gato (Cat)
    'D': ['🐶', '🍩'],            // Perro (Dog), Dona
    'E': ['🐘', '⭐'],            // Elefante, Estrella
    'F': ['🐸', '🍓', '🚀'],      // Rana (Frog), Fresa, Fuego/Fire
    'G': ['🦍', '🍇'],           // Gorila, Uvas (Grapes)
    'H': ['🏠', '🌺'],           // Casa (House), Flor de hibisco
    'I': ['🏝️', '🦎'],          // Isla, Iguana
    'J': ['🧃', '🤹'],          // Jugo, Juglar (Juggler)
    'K': ['🥝', '🔑'],          // Kiwi, Llave (Key)
    'L': ['🦁', '🍋'],          // León, Limón
    'M': ['🌝', '🍈', '🐒'],    // Luna (Moon), Melón, Mono
    'N': ['👃', '🥜'],          // Nariz, Nuez
    'O': ['🐻', '👁️', '🍊'],   // Oso, Ojo, Naranja (Orange)
    'P': ['🍍', '🅿️', '🐼'],   // Piña, Letra P, Panda
    'Q': ['👸', '❓'],          // Reina (Queen), Pregunta (Question)
    'R': ['🚀', '🌈'],         // Cohete (Rocket), Arcoíris (Rainbow)
    'S': ['🌞', '🐍', '🍓'],   // Sol, Serpiente, Strawberry
    'T': ['🐯', '🌮', '🌳'],   // Tigre, Taco, Tronco (Tree trunk)
    'U': ['🦄', '🍇'],        // Unicornio, Uvas
    'V': ['🎻', '🌋'],       // Violín, Volcán
    'W': ['🌊', '🪄'],       // Ola (Wave), Varita mágica (Wand)
    'X': ['❌', '🎶'],       // Equis, Xilófono
    'Y': ['🧶', '☯️'],      // Yarn (hilo), Yin yang
    'Z': ['🦓', '⚡'],      // Cebra (Zebra), Rayo (Zap)
  };

  late String correctLetter;
  late String emoji;
  late List<String> options;
  bool dragEmoji = true;
  bool isCompleted = false;

  final FlutterTts tts = FlutterTts();
  final AudioPlayer audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  Future<void> _startNewGame() async {
    setState(() {
      isCompleted = false;
      dragEmoji = Random().nextBool();
    });

    final keys = emojisPorLetra.keys.toList();
    correctLetter = keys[Random().nextInt(keys.length)];
    final emojiList = emojisPorLetra[correctLetter]!;
    emoji = emojiList[Random().nextInt(emojiList.length)];

    options = [correctLetter];
    while (options.length < 3) { // Cambiado de 4 a 3 opciones
      final rand = keys[Random().nextInt(keys.length)];
      if (!options.contains(rand)) options.add(rand);
    }
    options.shuffle();

    String instruction = dragEmoji
        ? "Arrastra el emoji a la letra correcta."
        : "Arrastra la letra correcta al emoji.";
    await tts.speak(instruction);
  }

  Future<void> _playSound(String path) async {
    await audioPlayer.stop();
    await audioPlayer.play(AssetSource(path));
  }

  void _onCorrect() async {
    await _playSound('sounds/burbujas.mp3');
    setState(() {
      isCompleted = true;
    });
    Future.delayed(Duration(seconds: 3), _startNewGame);
  }

  void _onWrong() async {
    await _playSound('sounds/error.mp3');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Juego del Abecedario A–Z"),
        centerTitle: true,
        backgroundColor: Colors.pinkAccent,
      ),
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: dragEmoji
              ? _buildEmojiToLetter()
              : _buildLetterToEmoji(),
        ),
      ),
    );
  }

  /// Caso 1: arrastrar EMOJI → letra correcta
  List<Widget> _buildEmojiToLetter() {
    return [
      Draggable<String>(
        data: correctLetter,
        feedback: _buildEmojiContainer(emoji),
        childWhenDragging: Opacity(
          opacity: 0.4,
          child: _buildEmojiContainer(emoji),
        ),
        child: _buildEmojiContainer(emoji),
      ),
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: options.map((letter) {
          return DragTarget<String>(
            builder: (context, candidate, rejected) {
              return _buildLetterContainer(letter);
            },
            onAccept: (data) {
              if (data == letter) {
                _onCorrect();
              } else {
                _onWrong();
              }
            },
          );
        }).toList(),
      ),
    ];
  }

  /// Caso 2: arrastrar LETRA → emoji
  List<Widget> _buildLetterToEmoji() {
    return [
      DragTarget<String>(
        builder: (context, candidate, rejected) {
          return _buildEmojiContainer(emoji);
        },
        onAccept: (data) {
          if (data == correctLetter) {
            _onCorrect();
          } else {
            _onWrong();
          }
        },
      ),
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: options.map((letter) {
          return Draggable<String>(
            data: letter,
            feedback: _buildLetterContainer(letter),
            childWhenDragging: Opacity(
              opacity: 0.4,
              child: _buildLetterContainer(letter),
            ),
            child: _buildLetterContainer(letter),
          );
        }).toList(),
      ),
    ];
  }

  Widget _buildEmojiContainer(String emoji) {
    return Container(
      margin: EdgeInsets.all(10),
      width: 100,
      height: 100,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.yellow.shade100,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
      ),
      child: Text(
        emoji,
        style: TextStyle(fontSize: 48,decoration: TextDecoration.none),
      ),
    );
  }

  Widget _buildLetterContainer(String letter) {
    return Container(
      margin: EdgeInsets.all(10),
      width: 80,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.lightBlueAccent.shade100,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
      ),
      child: Text(
        letter,
        style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold,decoration: TextDecoration.none),
      ),
    );
  }
}