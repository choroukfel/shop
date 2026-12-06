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
    return Vetement(
      id: id,
      titre: lireTexte(data['nom']),
      categorie: lireTexte(data['categorie']),
      marque: lireTexte(data['marque']),
      taille: lireTexte(data['taille']),
      prix: lireNombre(data['prix']),
      imageUrl: lireTexte(data['imageUrl']),
      description: lireTexte(data['description']),
    );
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
