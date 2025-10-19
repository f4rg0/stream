import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AbecedarioSonidos extends StatefulWidget {
  @override
  _AbecedarioSonidosState createState() => _AbecedarioSonidosState();
}

class _AbecedarioSonidosState extends State<AbecedarioSonidos>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();
  
  int gameMode = 0; // 0 = letra, 1 = palabra
  int? selectedLetter;
  bool showingWord = false;
  bool isUpperCase = true; // true = mayúsculas, false = minúsculas
  
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // Datos del abecedario español mexicano
  final List<Map<String, dynamic>> abecedarioData = [
    {
      'letra': 'A',
      'color': Colors.red,
      'audio_letra': 'A',
      'audio_palabra': 'Agua',
      'emoji_palabra': '💧',
      'ejemplo_palabra': 'AGUA',
    },
    {
      'letra': 'B',
      'color': Colors.blue,
      'audio_letra': 'Be',
      'audio_palabra': 'Burro',
      'emoji_palabra': '🫏',
      'ejemplo_palabra': 'BURRO',
    },
    {
      'letra': 'C',
      'color': Colors.orange,
      'audio_letra': 'Ce',
      'audio_palabra': 'Casa',
      'emoji_palabra': '🏠',
      'ejemplo_palabra': 'CASA',
    },
    {
      'letra': 'D',
      'color': Colors.green,
      'audio_letra': 'De',
      'audio_palabra': 'Dado',
      'emoji_palabra': '🎲',
      'ejemplo_palabra': 'DADO',
    },
    {
      'letra': 'E',
      'color': Colors.purple,
      'audio_letra': 'E',
      'audio_palabra': 'Elote',
      'emoji_palabra': '🌽',
      'ejemplo_palabra': 'ELOTE',
    },
    {
      'letra': 'F',
      'color': Colors.pink,
      'audio_letra': 'Efe',
      'audio_palabra': 'Flor',
      'emoji_palabra': '🌸',
      'ejemplo_palabra': 'FLOR',
    },
    {
      'letra': 'G',
      'color': Colors.teal,
      'audio_letra': 'Ge',
      'audio_palabra': 'Gato',
      'emoji_palabra': '🐱',
      'ejemplo_palabra': 'GATO',
    },
    {
      'letra': 'H',
      'color': Colors.indigo,
      'audio_letra': 'Ache',
      'audio_palabra': 'Helado',
      'emoji_palabra': '🍦',
      'ejemplo_palabra': 'HELADO',
    },
    {
      'letra': 'I',
      'color': Colors.cyan,
      'audio_letra': 'I',
      'audio_palabra': 'Iglesia',
      'emoji_palabra': '⛪',
      'ejemplo_palabra': 'IGLESIA',
    },
    {
      'letra': 'J',
      'color': Colors.amber,
      'audio_letra': 'Jota',
      'audio_palabra': 'Jaguar',
      'emoji_palabra': '🐆',
      'ejemplo_palabra': 'JAGUAR',
    },
    {
      'letra': 'K',
      'color': Colors.deepOrange,
      'audio_letra': 'Ka',
      'audio_palabra': 'Kilo',
      'emoji_palabra': '⚖️',
      'ejemplo_palabra': 'KILO',
    },
    {
      'letra': 'L',
      'color': Colors.lightGreen,
      'audio_letra': 'Ele',
      'audio_palabra': 'Luna',
      'emoji_palabra': '🌙',
      'ejemplo_palabra': 'LUNA',
    },
    {
      'letra': 'M',
      'color': Colors.brown,
      'audio_letra': 'Eme',
      'audio_palabra': 'Maíz',
      'emoji_palabra': '🌽',
      'ejemplo_palabra': 'MAÍZ',
    },
    {
      'letra': 'N',
      'color': Colors.blueGrey,
      'audio_letra': 'Ene',
      'audio_palabra': 'Nube',
      'emoji_palabra': '☁️',
      'ejemplo_palabra': 'NUBE',
    },
    {
      'letra': 'Ñ',
      'color': Color(0xFFD32F2F),
      'audio_letra': 'Eñe',
      'audio_palabra': 'Niño',
      'emoji_palabra': '👶',
      'ejemplo_palabra': 'NIÑO',
    },
    {
      'letra': 'O',
      'color': Color(0xFFE65100),
      'audio_letra': 'O',
      'audio_palabra': 'Oso',
      'emoji_palabra': '🐻',
      'ejemplo_palabra': 'OSO',
    },
    {
      'letra': 'P',
      'color': Color(0xFF7B1FA2),
      'audio_letra': 'Pe',
      'audio_palabra': 'Perro',
      'emoji_palabra': '🐶',
      'ejemplo_palabra': 'PERRO',
    },
    {
      'letra': 'Q',
      'color': Color(0xFFC2185B),
      'audio_letra': 'Cu',
      'audio_palabra': 'Queso',
      'emoji_palabra': '🧀',
      'ejemplo_palabra': 'QUESO',
    },
    {
      'letra': 'R',
      'color': Color(0xFFD32F2F),
      'audio_letra': 'Erre',
      'audio_palabra': 'Rosa',
      'emoji_palabra': '🌹',
      'ejemplo_palabra': 'ROSA',
    },
    {
      'letra': 'S',
      'color': Color(0xFF388E3C),
      'audio_letra': 'Ese',
      'audio_palabra': 'Sol',
      'emoji_palabra': '☀️',
      'ejemplo_palabra': 'SOL',
    },
    {
      'letra': 'T',
      'color': Color(0xFF1976D2),
      'audio_letra': 'Te',
      'audio_palabra': 'Taco',
      'emoji_palabra': '🌮',
      'ejemplo_palabra': 'TACO',
    },
    {
      'letra': 'U',
      'color': Color(0xFF512DA8),
      'audio_letra': 'U',
      'audio_palabra': 'Uva',
      'emoji_palabra': '🍇',
      'ejemplo_palabra': 'UVA',
    },
    {
      'letra': 'V',
      'color': Color(0xFF388E3C),
      'audio_letra': 'Uve',
      'audio_palabra': 'Vaca',
      'emoji_palabra': '🐄',
      'ejemplo_palabra': 'VACA',
    },
    {
      'letra': 'W',
      'color': Color(0xFF303F9F),
      'audio_letra': 'Doble ve',
      'audio_palabra': 'Wifi',
      'emoji_palabra': '📶',
      'ejemplo_palabra': 'WIFI',
    },
    {
      'letra': 'X',
      'color': Color(0xFFE65100),
      'audio_letra': 'Equis',
      'audio_palabra': 'Xilófono',
      'emoji_palabra': '🎵',
      'ejemplo_palabra': 'XILÓFONO',
    },
    {
      'letra': 'Y',
      'color': Color(0xFFF57C00),
      'audio_letra': 'Ye',
      'audio_palabra': 'Yoyo',
      'emoji_palabra': '🪀',
      'ejemplo_palabra': 'YOYO',
    },
    {
      'letra': 'Z',
      'color': Color(0xFF00695C),
      'audio_letra': 'Zeta',
      'audio_palabra': 'Zapato',
      'emoji_palabra': '👟',
      'ejemplo_palabra': 'ZAPATO',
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
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void initTts() async {
    await flutterTts.setLanguage("es-MX");
    await flutterTts.setSpeechRate(0.5); // Velocidad normal más lenta y clara
    await flutterTts.setPitch(1.2);
  }

  void playLetterAudio(int index) async {
    setState(() {
      selectedLetter = index;
      showingWord = false;
    });
    
    _pulseController.forward().then((_) {
      _pulseController.reverse();
    });

    if (gameMode == 0) {
      await flutterTts.speak(abecedarioData[index]['audio_letra']);
      // En modo letra, resetear la selección después de medio segundo
      Future.delayed(Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            selectedLetter = null;
          });
        }
      });
    } else {
      setState(() {
        showingWord = true;
      });
      await flutterTts.speak(abecedarioData[index]['audio_palabra']);
      
      // Mantener la palabra visible por 5 segundos para que los niños la vean bien
      Future.delayed(Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            showingWord = false;
            selectedLetter = null;
          });
        }
      });
    }
  }

  void switchGameMode() {
    setState(() {
      gameMode = gameMode == 0 ? 1 : 0;
      selectedLetter = null;
      showingWord = false;
    });
  }

  void toggleCase() {
    setState(() {
      isUpperCase = !isUpperCase;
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
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;
    
    return Scaffold(
      
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade200,
              Colors.indigo.shade200,
              Colors.blue.shade200,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    _buildModeSelector(isSmallScreen),
                    SizedBox(height: 8),
                   // _buildInstructions(isSmallScreen),
                  ],
                ),
              ),
              Expanded(
                child: showingWord && selectedLetter != null
                    ? _buildSplitView(isSmallScreen)
                    : _buildAbecedarioGrid(isSmallScreen),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeSelector(bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(6),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (gameMode != 0) switchGameMode();
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 4 : 6),
                decoration: BoxDecoration(
                  color: gameMode == 0 ? Colors.deepPurple.shade600 : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.spellcheck,
                      color: gameMode == 0 ? Colors.white : Colors.grey.shade600,
                      size: isSmallScreen ? 22 : 26,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'LETRAS',
                      style: TextStyle(
                        color: gameMode == 0 ? Colors.white : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 11 : 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 6),
          // Botón de mayúsculas/minúsculas en el medio
          GestureDetector(
            onTap: toggleCase,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 8 : 10,
                vertical: isSmallScreen ? 6 : 8,
              ),
              decoration: BoxDecoration(
                color: Colors.amber.shade400,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withOpacity(0.3),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isUpperCase ? Icons.text_fields : Icons.text_format,
                    color: Colors.white,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  SizedBox(height: 2),
                  Text(
                    isUpperCase ? 'Aa' : 'aa',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: isSmallScreen ? 10 : 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (gameMode != 1) switchGameMode();
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 4 : 6),
                decoration: BoxDecoration(
                  color: gameMode == 1 ? Colors.deepPurple.shade600 : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.book,
                      color: gameMode == 1 ? Colors.white : Colors.grey.shade600,
                      size: isSmallScreen ? 22 : 26,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'PALABRAS',
                      style: TextStyle(
                        color: gameMode == 1 ? Colors.white : Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 11 : 13,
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

  Widget _buildInstructions(bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(isSmallScreen ? 10 : 14),
      child: Row(
        children: [
          Icon(
            gameMode == 0 ? Icons.touch_app : Icons.hearing,
            color: Colors.deepPurple.shade700,
            size: isSmallScreen ? 18 : 22,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              gameMode == 0 
                ? 'Toca una letra para escuchar'
                : 'Toca una letra para la palabra',
              style: TextStyle(
                fontSize: isSmallScreen ? 13 : 15,
                fontWeight: FontWeight.w600,
                color: Colors.deepPurple.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitView(bool isSmallScreen) {
    if (selectedLetter == null) return SizedBox.shrink();
    
    final letraData = abecedarioData[selectedLetter!];
    Color baseColor = letraData['color'];
    
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: Row(
        children: [
          // Panel izquierdo: Grid de letras
          Expanded(
            flex: isSmallScreen ? 3 : 2,
            child: _buildAbecedarioGrid(isSmallScreen, compact: true),
          ),
          SizedBox(width: 8),
          // Panel derecho: Palabra y emoji
          Expanded(
            flex: isSmallScreen ? 2 : 1,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    letraData['emoji_palabra'],
                    style: TextStyle(fontSize: isSmallScreen ? 60 : 80),
                  ),
                  SizedBox(height: isSmallScreen ? 12 : 16),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: letraData['letra'],
                            style: TextStyle(
                              fontSize: isSmallScreen ? 24 : 32,
                              fontWeight: FontWeight.bold,
                              color: baseColor,
                            ),
                          ),
                          TextSpan(
                            text: letraData['ejemplo_palabra'].substring(1),
                            style: TextStyle(
                              fontSize: isSmallScreen ? 24 : 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 8 : 12),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 10 : 14,
                      vertical: isSmallScreen ? 6 : 8,
                    ),
                    decoration: BoxDecoration(
                      color: baseColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Con ${letraData['letra']}',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 12 : 14,
                        fontWeight: FontWeight.w600,
                        color: _getDarkerColor(baseColor),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbecedarioGrid(bool isSmallScreen, {bool compact = false}) {
    // Calcular el tamaño de las letras según el espacio disponible
    double letterSize = compact 
        ? (isSmallScreen ? 48 : 55) 
        : (isSmallScreen ? 58 : 68);
    
    double spacing = compact ? 6 : 8;
    
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Center(
        child: Wrap(
          spacing: spacing,
          runSpacing: spacing,
          alignment: WrapAlignment.center,
          children: abecedarioData.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> letraData = entry.value;
            
            bool isSelected = selectedLetter == index;
            Color baseColor = letraData['color'];
            
            return GestureDetector(
              onTap: () => playLetterAudio(index),
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: isSelected ? _pulseAnimation.value : 1.0,
                    child: Container(
                      width: letterSize,
                      height: letterSize,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getLighterColor(baseColor),
                            _getDarkerColor(baseColor),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: baseColor.withOpacity(0.3),
                            blurRadius: isSelected ? 12 : 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isUpperCase 
                              ? letraData['letra'] 
                              : letraData['letra'].toLowerCase(),
                            style: TextStyle(
                              fontSize: compact 
                                  ? (isSmallScreen ? 22 : 26)
                                  : (isSmallScreen ? 26 : 30),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.3),
                                  offset: Offset(1, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          if (gameMode == 1 && !compact)
                            Text(
                              letraData['emoji_palabra'],
                              style: TextStyle(
                                fontSize: isSmallScreen ? 12 : 14,
                              ),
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
      ),
    );
  }
}