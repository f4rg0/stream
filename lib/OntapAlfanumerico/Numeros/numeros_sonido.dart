import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class NumerosSonido extends StatefulWidget {
  @override
  _NumerosSonidoState createState() => _NumerosSonidoState();
}

class _NumerosSonidoState extends State<NumerosSonido>
    with TickerProviderStateMixin {
  FlutterTts flutterTts = FlutterTts();
  
  int gameMode = 0; // 0 = numero, 1 = cantidad
  int? selectedNumber;
  bool showingExample = false;
  
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // Datos de los números
  final List<Map<String, dynamic>> numerosData = [
    {
      'numero': '0',
      'color': Colors.grey,
      'audio_numero': 'Cero',
      'audio_ejemplo': 'Cero. No hay nada',
      'emoji_ejemplo': '',
      'ejemplo_texto': 'CERO',
      'descripcion': 'No hay objetos',
    },
    {
      'numero': '1',
      'color': Colors.red,
      'audio_numero': 'Uno',
      'audio_ejemplo': 'Uno. Una estrella',
      'emoji_ejemplo': '⭐',
      'ejemplo_texto': 'UNO',
      'descripcion': 'Una estrella',
    },
    {
      'numero': '2',
      'color': Colors.orange,
      'audio_numero': 'Dos',
      'audio_ejemplo': 'Dos. Dos corazones',
      'emoji_ejemplo': '❤️❤️',
      'ejemplo_texto': 'DOS',
      'descripcion': 'Dos corazones',
    },
    {
      'numero': '3',
      'color': Colors.yellow,
      'audio_numero': 'Tres',
      'audio_ejemplo': 'Tres. Tres flores',
      'emoji_ejemplo': '🌸🌸🌸',
      'ejemplo_texto': 'TRES',
      'descripcion': 'Tres flores',
    },
    {
      'numero': '4',
      'color': Colors.green,
      'audio_numero': 'Cuatro',
      'audio_ejemplo': 'Cuatro. Cuatro manzanas',
      'emoji_ejemplo': '🍎🍎🍎🍎',
      'ejemplo_texto': 'CUATRO',
      'descripcion': 'Cuatro manzanas',
    },
    {
      'numero': '5',
      'color': Colors.blue,
      'audio_numero': 'Cinco',
      'audio_ejemplo': 'Cinco. Cinco pelotas',
      'emoji_ejemplo': '⚽⚽⚽⚽⚽',
      'ejemplo_texto': 'CINCO',
      'descripcion': 'Cinco pelotas',
    },
    {
      'numero': '6',
      'color': Colors.indigo,
      'audio_numero': 'Seis',
      'audio_ejemplo': 'Seis. Seis globos',
      'emoji_ejemplo': '🎈🎈🎈🎈🎈🎈',
      'ejemplo_texto': 'SEIS',
      'descripcion': 'Seis globos',
    },
    {
      'numero': '7',
      'color': Colors.purple,
      'audio_numero': 'Siete',
      'audio_ejemplo': 'Siete. Siete caritas felices',
      'emoji_ejemplo': '😊😊😊😊😊😊😊',
      'ejemplo_texto': 'SIETE',
      'descripcion': 'Siete caritas',
    },
    {
      'numero': '8',
      'color': Colors.pink,
      'audio_numero': 'Ocho',
      'audio_ejemplo': 'Ocho. Ocho dulces',
      'emoji_ejemplo': '🍭🍭🍭🍭🍭🍭🍭🍭',
      'ejemplo_texto': 'OCHO',
      'descripcion': 'Ocho dulces',
    },
    {
      'numero': '9',
      'color': Colors.teal,
      'audio_numero': 'Nueve',
      'audio_ejemplo': 'Nueve. Nueve estrellas',
      'emoji_ejemplo': '⭐⭐⭐⭐⭐⭐⭐⭐⭐',
      'ejemplo_texto': 'NUEVE',
      'descripcion': 'Nueve estrellas',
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
    await flutterTts.setSpeechRate(0.7);
    await flutterTts.setPitch(1.3);
  }

  void playNumberAudio(int index) async {
    setState(() {
      selectedNumber = index;
      showingExample = false;
    });
    
    _pulseController.forward().then((_) {
      _pulseController.reverse();
    });

    if (gameMode == 0) {
      // Modo número
      await flutterTts.speak(numerosData[index]['audio_numero']);
    } else {
      // Modo cantidad
      setState(() {
        showingExample = true;
      });
      await flutterTts.speak(numerosData[index]['audio_ejemplo']);
      
      // Ocultar el ejemplo después de 4 segundos
      Future.delayed(Duration(seconds: 4), () {
        if (mounted) {
          setState(() {
            showingExample = false;
          });
        }
      });
    }
    
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          selectedNumber = null;
        });
      }
    });
  }

  void switchGameMode() {
    setState(() {
      gameMode = gameMode == 0 ? 1 : 0;
      selectedNumber = null;
      showingExample = false;
    });
  }

  // Función auxiliar para obtener una cantidad limitada de emojis
  String getLimitedEmojis(String emojiString, int maxEmojis) {
    if (emojiString.isEmpty) return '';
    
    List<String> emojis = [];
    for (int i = 0; i < emojiString.length; i += 2) {
      if (emojis.length >= maxEmojis) break;
      if (i + 1 < emojiString.length) {
        emojis.add(emojiString.substring(i, i + 2));
      }
    }
    return emojis.join('');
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade200,
              Colors.cyan.shade200,
              Colors.teal.shade200,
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
                Expanded(
                  child: _buildNumerosGrid(),
                ),
                if (showingExample) _buildExampleDisplay(),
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
                  color: gameMode == 0 ? Colors.blue.shade600 : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.looks_one,
                      color: gameMode == 0 ? Colors.white : Colors.grey.shade600,
                      size: 28,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'NÚMEROS',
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
                  color: gameMode == 1 ? Colors.blue.shade600 : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: gameMode == 1 ? Colors.white : Colors.grey.shade600,
                      size: 28,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'CONTAR',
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

  Widget _buildNumerosGrid() {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate how many items can fit in a row based on available width
          double itemWidth = 100;
          double spacing = 15;
          int crossAxisCount = ((constraints.maxWidth + spacing) / (itemWidth + spacing)).floor();
          
          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: 1.0,
            ),
            itemCount: numerosData.length,
            itemBuilder: (context, index) {
              Map<String, dynamic> numeroData = numerosData[index];
              bool isSelected = selectedNumber == index;
              
              return GestureDetector(
                onTap: () => playNumberAudio(index),
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: isSelected ? _pulseAnimation.value : 1.0,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              numeroData['color'].shade300,
                              numeroData['color'].shade600,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: numeroData['color'].withOpacity(0.4),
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
                              numeroData['numero'],
                              style: TextStyle(
                                fontSize: 40,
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
                            if (gameMode == 1 && numeroData['numero'] != '0')
                              Container(
                                margin: EdgeInsets.only(top: 4),
                                constraints: BoxConstraints(maxHeight: 20),
                                child: Text(
                                  getLimitedEmojis(numeroData['emoji_ejemplo'], 3),
                                  style: TextStyle(fontSize: 12),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildExampleDisplay() {
    if (selectedNumber == null) return SizedBox.shrink();

    final numeroData = numerosData[selectedNumber!];
    final size = MediaQuery.of(context).size;
    // Usar modo horizontal si la pantalla está en landscape o si la pantalla es muy estrecha (móvil en vertical pequeño)
    final bool useHorizontal = size.width > size.height || size.width < 450;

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
      child: useHorizontal
          ? Row(
              children: [
                // Izquierda: número grande + emojis
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        numeroData['numero'],
                        style: TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.bold,
                          color: numeroData['color'],
                        ),
                      ),
                      SizedBox(height: 12),
                      if (numeroData['numero'] != '0')
                        Container(
                          constraints: BoxConstraints(maxWidth: 180, maxHeight: 80),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: _buildEmojiList(numeroData['emoji_ejemplo']),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                // Derecha: texto y descripción
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        numeroData['ejemplo_texto'],
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: numeroData['color'].shade700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: numeroData['color'].withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          numeroData['descripcion'],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: numeroData['color'].shade700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Mostrar el número grande
                  Text(
                    numeroData['numero'],
                    style: TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                      color: numeroData['color'],
                    ),
                  ),
                  SizedBox(height: 12),

                  // Mostrar los emojis en filas organizadas
                  if (numeroData['numero'] != '0') ...[
                    Container(
                      constraints: BoxConstraints(maxWidth: 250, maxHeight: 100),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: _buildEmojiList(numeroData['emoji_ejemplo']),
                      ),
                    ),
                    SizedBox(height: 12),
                  ],

                  // Texto del número
                  Text(
                    numeroData['ejemplo_texto'],
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: numeroData['color'].shade700,
                    ),
                  ),
                  SizedBox(height: 8),

                  // Descripción
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: numeroData['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      numeroData['descripcion'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: numeroData['color'].shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  List<Widget> _buildEmojiList(String emojis) {
    List<Widget> emojiWidgets = [];
    for (int i = 0; i < emojis.length; i += 2) {
      if (i + 1 < emojis.length) {
        String emoji = emojis.substring(i, i + 2);
        emojiWidgets.add(
          Text(
            emoji,
            style: TextStyle(fontSize: 24),
          ),
        );
      }
    }
    return emojiWidgets;
  }
}