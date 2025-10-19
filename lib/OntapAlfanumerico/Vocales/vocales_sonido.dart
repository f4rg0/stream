import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VocalesSonido extends StatefulWidget {
  @override
  _VocalesSonidoState createState() => _VocalesSonidoState();
}

class _VocalesSonidoState extends State<VocalesSonido>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();
  
  int gameMode = 0; // 0 = vocal, 1 = palabra
  int? selectedVocal;
  bool showingWord = false;
  
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // Datos de las vocales
  final List<Map<String, dynamic>> vocalesData = [
    {
      'vocal': 'A',
      'color': Colors.red,
      'audio_vocal': 'A',
      'audio_palabra': 'Avión',
      'emoji_palabra': '✈️',
      'ejemplo_palabra': 'AVIÓN',
    },
    {
      'vocal': 'E',
      'color': Colors.green,
      'audio_vocal': 'E',
      'audio_palabra': 'Elefante',
      'emoji_palabra': '🐘',
      'ejemplo_palabra': 'ELEFANTE',
    },
    {
      'vocal': 'I',
      'color': Colors.blue,
      'audio_vocal': 'I',
      'audio_palabra': 'Iguana',
      'emoji_palabra': '🦎',
      'ejemplo_palabra': 'IGUANA',
    },
    {
      'vocal': 'O',
      'color': Colors.orange,
      'audio_vocal': 'O',
      'audio_palabra': 'Oso',
      'emoji_palabra': '🐻',
      'ejemplo_palabra': 'OSO',
    },
    {
      'vocal': 'U',
      'color': Colors.purple,
      'audio_vocal': 'U',
      'audio_palabra': 'Uva',
      'emoji_palabra': '🍇',
      'ejemplo_palabra': 'UVA',
    },
  ];

  @override
  void initState() {
    super.initState();
    initTts();
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void initTts() async {
    await flutterTts.setLanguage("es-ES");
    await flutterTts.setSpeechRate(0.8);
    await flutterTts.setPitch(1.2);
  }

  void playVocalAudio(int index) async {
    setState(() {
      selectedVocal = index;
      showingWord = false;
    });
    
    _pulseController.forward().then((_) {
      _pulseController.reverse();
    });

    if (gameMode == 0) {
      // Modo vocal
      await flutterTts.speak(vocalesData[index]['audio_vocal']);
    } else {
      // Modo palabra
      setState(() {
        showingWord = true;
      });
      await flutterTts.speak(vocalesData[index]['audio_palabra']);
      
      // Ocultar la palabra después de 3 segundos
      Future.delayed(Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            showingWord = false;
          });
        }
      });
    }
    
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          selectedVocal = null;
        });
      }
    });
  }

  void switchGameMode() {
    setState(() {
      gameMode = gameMode == 0 ? 1 : 0;
      selectedVocal = null;
      showingWord = false;
    });
  }

  @override
  void dispose() {
    flutterTts.stop();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Aprende las Vocales'),
        backgroundColor: Colors.indigo.shade400,
        foregroundColor: Colors.white,
        elevation: 0,
        // Flecha personalizada con estilo
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: GestureDetector(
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
        ),
        actions: [
          IconButton(
            onPressed: () async {
              if (gameMode == 0) {
                await flutterTts.speak("Modo vocales. Toca una vocal para escucharla");
              } else {
                await flutterTts.speak("Modo palabras. Toca una vocal para escuchar una palabra que empieza con esa vocal");
              }
            },
            icon: Icon(Icons.help_outline),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.indigo.shade200,
              Colors.purple.shade200,
              Colors.pink.shade200,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildModeSelector(),
                SizedBox(height: 20),
                _buildInstructions(),
                SizedBox(height: 30),
                Expanded(
                  child: _buildVocalesGrid(),
                ),
                if (showingWord) _buildWordDisplay(),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      padding: EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (gameMode != 0) switchGameMode();
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: gameMode == 0 ? Colors.indigo.shade400 : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.volume_up,
                      color: gameMode == 0 ? Colors.white : Colors.grey.shade600,
                      size: 28,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'VOCALES',
                      style: TextStyle(
                        color: gameMode == 0 ? Colors.white : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (gameMode != 1) switchGameMode();
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: gameMode == 1 ? Colors.indigo.shade400 : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.abc,
                      color: gameMode == 1 ? Colors.white : Colors.grey.shade600,
                      size: 28,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'PALABRAS',
                      style: TextStyle(
                        color: gameMode == 1 ? Colors.white : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            gameMode == 0 ? Icons.touch_app : Icons.hearing,
            color: Colors.indigo.shade600,
            size: 24,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              gameMode == 0 
                ? 'Toca una vocal para escuchar su sonido'
                : 'Toca una vocal para escuchar una palabra',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.indigo.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVocalesGrid() {
    return Center(
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        children: vocalesData.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> vocalData = entry.value;
          
          bool isSelected = selectedVocal == index;
          
          return GestureDetector(
            onTap: () => playVocalAudio(index),
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: isSelected ? _pulseAnimation.value : 1.0,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          vocalData['color'].shade300,
                          vocalData['color'].shade500,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: vocalData['color'].withOpacity(0.4),
                          blurRadius: isSelected ? 20 : 15,
                          offset: Offset(0, 8),
                        ),
                      ],
                      border: Border.all(
                        color: Colors.white,
                        width: isSelected ? 4 : 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          vocalData['vocal'],
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                offset: Offset(2, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        if (gameMode == 1)
                          Text(
                            vocalData['emoji_palabra'],
                            style: TextStyle(fontSize: 24),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWordDisplay() {
    if (selectedVocal == null) return SizedBox.shrink();
    
    final vocalData = vocalesData[selectedVocal!];
    
    return Container(
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            vocalData['emoji_palabra'],
            style: TextStyle(fontSize: 60),
          ),
          SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: vocalData['vocal'],
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: vocalData['color'],
                  ),
                ),
                TextSpan(
                  text: vocalData['ejemplo_palabra'].substring(1),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: vocalData['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Empieza con ${vocalData['vocal']}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: vocalData['color'].shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}