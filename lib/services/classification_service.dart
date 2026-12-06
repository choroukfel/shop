import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';

class ClassificationService {
  static const categories = [
    'Pantalon',
    'Short',
    'Haut',
    'Pull',
    'Veste',
    'Robe',
    'Jupe',
    'Chaussures',
    'Accessoire',
    'Autre',
  ];

  static const _modele = 'gemini-3.5-flash-lite';

  static const _consigne =
      'Tu es un expert en mode. Analyse la photo et indique la catégorie du '
      'vêtement principal visible. Choisis exactement une valeur parmi : '
      'Pantalon (jean, jogging, chino), Short (bermuda), Haut (t-shirt, '
      'chemise, débardeur, polo, top), Pull (sweat, hoodie, gilet), Veste '
      '(manteau, blouson, doudoune), Robe, Jupe, Chaussures, Accessoire '
      '(sac, casquette, ceinture, écharpe, lunettes). Réponds Autre si '
      "l'image ne montre pas de vêtement.";

  GenerativeModel? _modeleGeneratif;

  GenerativeModel get _modeleIA => _modeleGeneratif ??=
      FirebaseAI.googleAI().generativeModel(
        model: _modele,
        generationConfig: GenerationConfig(
          temperature: 0,
          responseMimeType: 'application/json',
          responseSchema: Schema.object(
            properties: {
              'categorie': Schema.enumString(enumValues: categories),
            },
          ),
        ),
      );

  Future<String> classifier(Uint8List image, String mimeType) async {
    final reponse = await _modeleIA.generateContent([
      Content.multi([TextPart(_consigne), InlineDataPart(mimeType, image)]),
    ]);
    return extraireCategorie(reponse.text);
  }

  static String extraireCategorie(String? reponse) {
    if (reponse == null || reponse.trim().isEmpty) return 'Autre';
    var valeur = reponse.trim();
    try {
      final json = jsonDecode(valeur);
      if (json is Map && json['categorie'] != null) {
        valeur = json['categorie'].toString();
      } else if (json is String) {
        valeur = json;
      }
    } on FormatException {
      valeur = reponse;
    }
    final normalise = valeur.toLowerCase();
    for (final categorie in categories) {
      if (normalise.trim() == categorie.toLowerCase()) return categorie;
    }
    for (final categorie in categories) {
      if (normalise.contains(categorie.toLowerCase())) return categorie;
    }
    return 'Autre';
  }
}
