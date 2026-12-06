import '../utils/formatage.dart';

class Vetement {
  const Vetement({
    this.id = '',
    required this.titre,
    required this.categorie,
    required this.marque,
    required this.taille,
    required this.prix,
    required this.imageUrl,
    this.description = '',
  });

  final String id;
  final String titre;
  final String categorie;
  final String marque;
  final String taille;
  final double prix;
  final String imageUrl;
  final String description;

  factory Vetement.fromMap(String id, Map<String, dynamic> data) {
    final champs = {
      for (final entree in data.entries) entree.key.trim().toLowerCase(): entree.value,
    };
    Object? lire(List<String> cles) {
      for (final cle in cles) {
        if (champs[cle] != null) return champs[cle];
      }
      return null;
    }

    return Vetement(
      id: id,
      titre: lireTexte(lire(['nom', 'titre'])),
      categorie: _majuscule(lireTexte(lire(['categorie', 'catégorie'])), reste: true),
      marque: _majuscule(lireTexte(lire(['marque']))),
      taille: lireTexte(lire(['taille'])),
      prix: lireNombre(lire(['prix'])),
      imageUrl: lireTexte(lire(['imageurl', 'image'])),
      description: lireTexte(lire(['description'])),
    );
  }

  static String _majuscule(String texte, {bool reste = false}) {
    if (texte.isEmpty) return texte;
    final suite = texte.substring(1);
    return texte[0].toUpperCase() + (reste ? suite.toLowerCase() : suite);
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': titre,
      'categorie': categorie,
      'marque': marque,
      'taille': taille,
      'prix': prix,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}
