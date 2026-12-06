import '../utils/formatage.dart';
import 'vetement.dart';

class ArticlePanier {
  const ArticlePanier({
    this.id = '',
    required this.vetementId,
    required this.titre,
    required this.taille,
    required this.prix,
    required this.imageUrl,
  });

  final String id;
  final String vetementId;
  final String titre;
  final String taille;
  final double prix;
  final String imageUrl;

  factory ArticlePanier.depuisVetement(Vetement vetement) {
    return ArticlePanier(
      vetementId: vetement.id,
      titre: vetement.titre,
      taille: vetement.taille,
      prix: vetement.prix,
      imageUrl: vetement.imageUrl,
    );
  }

  factory ArticlePanier.fromMap(String id, Map<String, dynamic> data) {
    return ArticlePanier(
      id: id,
      vetementId: lireTexte(data['vetementId']),
      titre: lireTexte(data['nom']),
      taille: lireTexte(data['taille']),
      prix: lireNombre(data['prix']),
      imageUrl: lireTexte(data['imageUrl']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vetementId': vetementId,
      'nom': titre,
      'taille': taille,
      'prix': prix,
      'imageUrl': imageUrl,
    };
  }
}
