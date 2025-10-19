import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';

class VocalesDragDrop extends StatefulWidget {
  @override
  _VocalesDragDropState createState() => _VocalesDragDropState();
}

class _VocalesDragDropState extends State<VocalesDragDrop> {
  final Map<String, List<String>> emojisVocales = {
    'A': ['🌳', '✈️', '🐝'],
    'E': ['🐘', '⭐', '🌽'],
    'I': ['🏝️', '🦎', '🦟'],
    'O': ['🦻🏻', '👁️', '🐻'],
    'U': ['🦄', '🍇', '💅🏻'],
  };

  late String correctVowel;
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

    final keys = emojisVocales.keys.toList();
    correctVowel = keys[Random().nextInt(keys.length)];
    final emojiList = emojisVocales[correctVowel]!;
    emoji = emojiList[Random().nextInt(emojiList.length)];

    // Generar opciones de vocales mezcladas
    final allVowels = List<String>.from(keys);
    options = [correctVowel];
    
    // Añadir vocales incorrectas aleatorias
    while (options.length < 3) {
      final randomVowel = allVowels[Random().nextInt(allVowels.length)];
      if (!options.contains(randomVowel)) {
        options.add(randomVowel);
      }
    }
    options.shuffle();

    // Decir instrucciones por TTS
    String instruction = dragEmoji
        ? "Arrastra el emoji a la vocal correcta."
        : "Arrastra la vocal correcta al emoji.";
    await tts.speak(instruction);
  }

  Future<void> _playSound(String path) async {
    try {
      await audioPlayer.stop();
      await audioPlayer.play(AssetSource(path));
    } catch (e) {
      print('Error playing sound: $e');
    }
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
        title: Text("Juego de Emojis y Vocales"),
        centerTitle: true,
        backgroundColor: Colors.pinkAccent,
      ),
      body: Center(
        child: isCompleted
            ? _buildSuccessWidget()
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: dragEmoji
                    ? _buildEmojiToVowel()
                    : _buildVowelToEmoji(),
              ),
      ),
    );
  }

  Widget _buildSuccessWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "¡Correcto!",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green),
        ),
        SizedBox(height: 20),
        CircularProgressIndicator(),
        SizedBox(height: 20),
        Text("Preparando siguiente ejercicio..."),
      ],
    );
  }

  /// Caso 1: arrastrar EMOJI hacia vocal
  List<Widget> _buildEmojiToVowel() {
    return [
      // Emoji a arrastrar
      Draggable<String>(
        data: emoji, // CORRECCIÓN: Enviar el emoji como dato, no la vocal
        feedback: _buildEmojiContainer(emoji),
        childWhenDragging: Opacity(
          opacity: 0.4,
          child: _buildEmojiContainer(emoji),
        ),
        child: _buildEmojiContainer(emoji),
      ),
      // Vocales destino
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: options.map((vowel) {
          return DragTarget<String>(
            builder: (context, candidateData, rejectedData) {
              return _buildVowelContainer(
                vowel,
                isTargeted: candidateData.isNotEmpty,
              );
            },
            onWillAccept: (data) => true,
            onAccept: (data) {
              // CORRECCIÓN: Comparar si la vocal objetivo es la correcta
              if (vowel == correctVowel) {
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

  /// Caso 2: arrastrar VOCAL hacia emoji
  List<Widget> _buildVowelToEmoji() {
    return [
      // Emoji destino
      DragTarget<String>(
        builder: (context, candidateData, rejectedData) {
          return _buildEmojiContainer(
            emoji,
            isTargeted: candidateData.isNotEmpty,
          );
        },
        onWillAccept: (data) => true,
        onAccept: (data) {
          // CORRECCIÓN: Comparar si la vocal arrastrada es la correcta
          if (data == correctVowel) {
            _onCorrect();
          } else {
            _onWrong();
          }
        },
      ),
      // Vocales a arrastrar
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: options.map((vowel) {
          return Draggable<String>(
            data: vowel,
            feedback: _buildVowelContainer(vowel),
            childWhenDragging: Opacity(
              opacity: 0.4,
              child: _buildVowelContainer(vowel),
            ),
            child: _buildVowelContainer(vowel),
          );
        }).toList(),
      ),
    ];
  }

  Widget _buildEmojiContainer(String emoji, {bool isTargeted = false}) {
    return Container(
      margin: EdgeInsets.all(10),
      width: 100,
      height: 100,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isTargeted ? Colors.yellow.shade300 : Colors.yellow.shade100,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
        border: isTargeted ? Border.all(color: Colors.blue, width: 3) : null,
      ),
      child: Text(
        emoji,
        style: TextStyle(fontSize: 48,decoration: TextDecoration.none),
      ),
    );
  }

  Widget _buildVowelContainer(String vowel, {bool isTargeted = false}) {
    return Container(
      margin: EdgeInsets.all(10),
      width: 80,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isTargeted ? Colors.lightBlueAccent.shade200 : Colors.lightBlueAccent.shade100,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
        border: isTargeted ? Border.all(color: Colors.blue, width: 3) : null,
      ),
      child: Text(
        vowel,
        style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold,decoration: TextDecoration.none),
      ),
    );
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }
}