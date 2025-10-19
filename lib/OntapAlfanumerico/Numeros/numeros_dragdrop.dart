import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';

class NumerosDragDrop extends StatefulWidget {
  @override
  _NumerosDragDropState createState() => _NumerosDragDropState();
}

class _NumerosDragDropState extends State<NumerosDragDrop> {
  final Map<String, List<String>> emojisNumeros = {
    '0': ['🚫', '⭕', '💫'],
    '1': ['🔴', '🏆', '📌'],
    '2': ['👀', '🦢', '🥈'],
    '3': ['🔺', '🍀', '🥉'],
    '4': ['🍀', '🚗', '🎸'],
    '5': ['⭐', '✋', '🏅'],
    '6': ['🎲', '🐛', '🔑'],
    '7': ['🌈', '🎰', '🔮'],
    '8': ['🎱', '🐙', '👓'],
    '9': ['🎈', '🐈', '👶'],
  };

  late String correctNumber;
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

    final keys = emojisNumeros.keys.toList();
    correctNumber = keys[Random().nextInt(keys.length)];
    final emojiList = emojisNumeros[correctNumber]!;
    emoji = emojiList[Random().nextInt(emojiList.length)];

    // Generar opciones de números mezcladas
    final allNumbers = List<String>.from(keys);
    options = [correctNumber];
    
    // Añadir números incorrectos aleatorios
    while (options.length < 3) {
      final randomNumber = allNumbers[Random().nextInt(allNumbers.length)];
      if (!options.contains(randomNumber)) {
        options.add(randomNumber);
      }
    }
    options.shuffle();

    // Decir instrucciones por TTS
    String instruction = dragEmoji
        ? "Arrastra el emoji al número correcto."
        : "Arrastra el número correcto al emoji.";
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
        title: Text("Juego de Emojis y Números"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Center(
        child: isCompleted
            ? _buildSuccessWidget()
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: dragEmoji
                    ? _buildEmojiToNumber()
                    : _buildNumberToEmoji(),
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

  /// Caso 1: arrastrar EMOJI hacia número
  List<Widget> _buildEmojiToNumber() {
    return [
      // Emoji a arrastrar
      Draggable<String>(
        data: emoji,
        feedback: _buildEmojiContainer(emoji),
        childWhenDragging: Opacity(
          opacity: 0.4,
          child: _buildEmojiContainer(emoji),
        ),
        child: _buildEmojiContainer(emoji),
      ),
      // Números destino
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: options.map((number) {
          return DragTarget<String>(
            builder: (context, candidateData, rejectedData) {
              return _buildNumberContainer(
                number,
                isTargeted: candidateData.isNotEmpty,
              );
            },
            onWillAccept: (data) => true,
            onAccept: (data) {
              if (number == correctNumber) {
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

  /// Caso 2: arrastrar NÚMERO hacia emoji
  List<Widget> _buildNumberToEmoji() {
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
          if (data == correctNumber) {
            _onCorrect();
          } else {
            _onWrong();
          }
        },
      ),
      // Números a arrastrar
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: options.map((number) {
          return Draggable<String>(
            data: number,
            feedback: _buildNumberContainer(number),
            childWhenDragging: Opacity(
              opacity: 0.4,
              child: _buildNumberContainer(number),
            ),
            child: _buildNumberContainer(number),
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
        color: isTargeted ? Colors.orange.shade300 : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
        border: isTargeted ? Border.all(color: Colors.blue, width: 3) : null,
      ),
      child: Text(
        emoji,
        style: TextStyle(fontSize: 48, decoration: TextDecoration.none),
      ),
    );
  }

  Widget _buildNumberContainer(String number, {bool isTargeted = false}) {
    return Container(
      margin: EdgeInsets.all(10),
      width: 80,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isTargeted ? Colors.green.shade300 : Colors.green.shade100,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
        border: isTargeted ? Border.all(color: Colors.blue, width: 3) : null,
      ),
      child: Text(
        number,
        style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, decoration: TextDecoration.none),
      ),
    );
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }
}