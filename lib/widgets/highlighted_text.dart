import 'package:flutter/material.dart';

// Resaltado automático de letra objetivo.
// La letra objetivo (y sus variantes con acento) se pinta SOLO en color
// naranja, sin fondo ni recuadro. Ninguna otra letra se resalta.
class HighlightedText extends StatelessWidget {
  final String text;
  final String? targetLetter;
  final TextStyle style;
  const HighlightedText({super.key, required this.text, required this.targetLetter, required this.style});

  List<String> _variants(String letter) {
    final upper = letter.toUpperCase();
    final lower = letter.toLowerCase();
    const accents = {
      'A': ['Á', 'á', 'À', 'à', 'Ä', 'ä'],
      'E': ['É', 'é', 'È', 'è', 'Ë', 'ë'],
      'I': ['Í', 'í', 'Ì', 'ì', 'Ï', 'ï'],
      'O': ['Ó', 'ó', 'Ò', 'ò', 'Ö', 'ö'],
      'U': ['Ú', 'ú', 'Ù', 'ù', 'Ü', 'ü'],
      'N': ['Ñ', 'ñ'],
    };
    return [upper, lower, ...?accents[upper]];
  }

  @override
  Widget build(BuildContext context) {
    if (targetLetter == null || targetLetter!.isEmpty) {
      return Text(text, style: style);
    }
    final variants = _variants(targetLetter!);
    final spans = <TextSpan>[];
    int i = 0;
    while (i < text.length) {
      bool matched = false;
      for (final v in variants) {
        if (i + v.length <= text.length && text.substring(i, i + v.length) == v) {
          spans.add(TextSpan(
            text: v,
            style: style.copyWith(
              color: const Color(0xFFB84E0F), // naranja oscuro opaco, sin fondo
              fontWeight: FontWeight.bold,
            ),
          ));
          i += v.length;
          matched = true;
          break;
        }
      }
      if (!matched) {
        spans.add(TextSpan(text: text[i], style: style));
        i++;
      }
    }
    return RichText(text: TextSpan(children: spans));
  }
}
