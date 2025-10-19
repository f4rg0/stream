// ============================================
// MAIN - PUNTO DE ENTRADA DE LA APP
// ============================================
import 'package:flutter/material.dart';
import 'package:stream/Puntosdecolores/Alfanumerico/lobbyalfanumerico.dart';
import 'package:stream/Puntosdecolores/Alfanumerico/puntosynumeros.dart';
import 'package:stream/Puntosdecolores/Alfanumerico/puntosyvocales.dart';
import 'package:stream/Puntosdecolores/Grafomotricidad/lineas_diagonal_inversa.dart';
import 'package:stream/Puntosdecolores/Grafomotricidad/lineas_diagonales.dart';
import 'package:stream/Puntosdecolores/Grafomotricidad/lineas_figuras.dart';
import 'package:stream/Puntosdecolores/Grafomotricidad/lineas_horizontales.dart';
import 'package:stream/Puntosdecolores/Grafomotricidad/lineas_verticales.dart';
import 'package:stream/Puntosdecolores/Grafomotricidad/lobbygrafomotricidad.dart';
import 'package:stream/Stream/puntosabecedario.dart';

import 'package:stream/menu_principal.dart';

void main() {
  runApp(LineasLearningApp());
}

class LineasLearningApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aprende a Trazar Líneas y Figuras',
      theme: ThemeData(
        fontFamily: 'Comic Sans MS',
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: 'menu_principal',
      routes: {
        'menu_principal': (context) => MenuPrincipal(),
        'lobby_grafomotricidad': (context) => LobbyGrafomotricidad(),
        'lobby_alfanumerico': (context) => LobbyAlfanumerico(),

        // Rutas para Líneas Horizontales
        'level_selection_lineas': (context) => LineasLevelSelectionScreen(),
        'linea_1': (context) => LineaActivity(linea: 'Linea 1'),
        'linea_2': (context) => LineaActivity(linea: 'Linea 2'),
        'linea_3': (context) => LineaActivity(linea: 'Linea 3'),
        'linea_4': (context) => LineaActivity(linea: 'Linea 4'),

        // Rutas para Líneas Verticales
        'level_selection_lineas_verticales': (context) =>
            LineasVerticalesLevelSelectionScreen(),
        'linea_vertical_1': (context) =>
            LineaVerticalActivity(linea: 'Linea Vertical 1'),
        'linea_vertical_2': (context) =>
            LineaVerticalActivity(linea: 'Linea Vertical 2'),
        'linea_vertical_3': (context) =>
            LineaVerticalActivity(linea: 'Linea Vertical 3'),
        'linea_vertical_4': (context) =>
            LineaVerticalActivity(linea: 'Linea Vertical 4'),
        'linea_vertical_5': (context) =>
            LineaVerticalActivity(linea: 'Linea Vertical 5'),

        // Rutas para Líneas Diagonales
        'level_selection_lineas_diagonales': (context) =>
            LineasDiagonalesLevelSelectionScreen(),
        'linea_diagonal_1': (context) =>
            LineaDiagonalActivity(lineaId: 'linea_diagonal_1'),
        'linea_diagonal_2': (context) =>
            LineaDiagonalActivity(lineaId: 'linea_diagonal_2'),
        'linea_diagonal_3': (context) =>
            LineaDiagonalActivity(lineaId: 'linea_diagonal_3'),
        'linea_diagonal_4': (context) =>
            LineaDiagonalActivity(lineaId: 'linea_diagonal_4'),
        'linea_diagonal_5': (context) =>
            LineaDiagonalActivity(lineaId: 'linea_diagonal_5'),

        // Rutas para Líneas Diagonales Inversas
        'level_selection_lineas_diagonales_inversas': (context) =>
            LineasDiagonalesInversasLevelSelectionScreen(),
        'linea_diagonal_inversa_1': (context) =>
            LineaDiagonalInversaActivity(linea: 'Linea Diagonal Inversa 1'),
        'linea_diagonal_inversa_2': (context) =>
            LineaDiagonalInversaActivity(linea: 'Linea Diagonal Inversa 2'),
        'linea_diagonal_inversa_3': (context) =>
            LineaDiagonalInversaActivity(linea: 'Linea Diagonal Inversa 3'),
        'linea_diagonal_inversa_4': (context) =>
            LineaDiagonalInversaActivity(linea: 'Linea Diagonal Inversa 4'),
        'linea_diagonal_inversa_5': (context) =>
            LineaDiagonalInversaActivity(linea: 'Linea Diagonal Inversa 5'),

        // Rutas para Figuras (USANDO LAS DEL ARCHIVO lineas_figuras.dart)
        'level_selection_figuras': (context) => FigurasLevelSelectionScreen(),
        'figura_1': (context) => FiguraActivity(figura: 'Circulo'),
        'figura_2': (context) => FiguraActivity(figura: 'Triangulo'),
        'figura_3': (context) => FiguraActivity(figura: 'Cuadrado'),
        'figura_4': (context) => FiguraActivity(figura: 'Rectangulo'),
        'figura_5': (context) => FiguraActivity(figura: 'Estrella'),
        'figura_6': (context) => FiguraActivity(figura: 'Espiral'),
        'figura_7': (context) => FiguraActivity(figura: 'Espiral Cuadrada'),
        'figura_8': (context) => FiguraActivity(figura: 'Corazon'),
        'figura_9': (context) => FiguraActivity(figura: 'Hexagono'),
        'figura_10': (context) => FiguraActivity(figura: 'Rombo'),
        'figura_11': (context) => FiguraActivity(figura: 'Pentagono'),
        'figura_12': (context) => FiguraActivity(figura: 'Ovalo'),
        'figura_13': (context) => FiguraActivity(figura: 'Circulo2'),
        'figura_14': (context) => FiguraActivity(figura: 'Triangulo2'),
        'figura_15': (context) => FiguraActivity(figura: 'Cuadrado2'),
        'figura_16': (context) => FiguraActivity(figura: 'Rectangulo2'),
        'figura_17': (context) => FiguraActivity(figura: 'Estrella2'),
        'figura_18': (context) => FiguraActivity(figura: 'Espiral2'),
        'figura_19': (context) => FiguraActivity(figura: 'Espiral Cuadrada2'),
        'figura_20': (context) => FiguraActivity(figura: 'Onda'),
        'figura_21': (context) => FiguraActivity(figura: 'Escalonada'),
        //alfanumerico
        'vocales_level_selection': (context) => VocalesLevelSelectionScreen(),
        'vocal_a': (context) => VowelActivity(vowel: 'A'),
        'vocal_e': (context) => VowelActivity(vowel: 'E'),
        'vocal_i': (context) => VowelActivity(vowel: 'I'),
        'vocal_o': (context) => VowelActivity(vowel: 'O'),
        'vocal_u': (context) => VowelActivity(vowel: 'U'),

        

        'abecedario_level_selection': (context) => LevelSelectionScreen(),
        'l_A': (context) => LetterActivity(letter: 'A'),
        'l_B': (context) => LetterActivity(letter: 'B'),
        'l_C': (context) => LetterActivity(letter: 'C'),
        'l_D': (context) => LetterActivity(letter: 'D'),
        'l_E': (context) => LetterActivity(letter: 'E'),
        'l_F': (context) => LetterActivity(letter: 'F'),
        'l_G': (context) => LetterActivity(letter: 'G'),
        'l_H': (context) => LetterActivity(letter: 'H'),
        'l_I': (context) => LetterActivity(letter: 'I'),
        'l_J': (context) => LetterActivity(letter: 'J'),
        'l_K': (context) => LetterActivity(letter: 'K'),
        'l_L': (context) => LetterActivity(letter: 'L'),
        'l_M': (context) => LetterActivity(letter: 'M'),
        'l_N': (context) => LetterActivity(letter: 'N'),
        'l_O': (context) => LetterActivity(letter: 'O'),
        'l_P': (context) => LetterActivity(letter: 'P'),
        'l_Q': (context) => LetterActivity(letter: 'Q'),
        'l_R': (context) => LetterActivity(letter: 'R'),
        'l_S': (context) => LetterActivity(letter: 'S'),
        'l_T': (context) => LetterActivity(letter: 'T'),
        'l_U': (context) => LetterActivity(letter: 'U'),
        'l_V': (context) => LetterActivity(letter: 'V'),
        'l_W': (context) => LetterActivity(letter: 'W'),
        'l_X': (context) => LetterActivity(letter: 'X'),
        'l_Y': (context) => LetterActivity(letter: 'Y'),
        'l_Z': (context) => LetterActivity(letter: 'Z'),

        'level_selection_numeros': (context) => LevelSelectionScreenNumber(),
        'n_0': (context) => NumberActivity(number: 0),
        'n_1': (context) => NumberActivity(number: 1),
        'n_2': (context) => NumberActivity(number: 2),
        'n_3': (context) => NumberActivity(number: 3),
        'n_4': (context) => NumberActivity(number: 4),
        'n_5': (context) => NumberActivity(number: 5),
        'n_6': (context) => NumberActivity(number: 6),
        'n_7': (context) => NumberActivity(number: 7),
        'n_8': (context) => NumberActivity(number: 8),
        'n_9': (context) => NumberActivity(number: 9),
      },
    );
  }
}
