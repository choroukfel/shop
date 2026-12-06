import '../utils/formatage.dart';

class ProfilUtilisateur {
  const ProfilUtilisateur({
    this.anniversaire = '',
    this.adresse = '',
    this.codePostal = '',
    this.ville = '',
  });

  final String anniversaire;
  final String adresse;
  final String codePostal;
  final String ville;

  factory ProfilUtilisateur.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const ProfilUtilisateur();
    return ProfilUtilisateur(
      anniversaire: lireTexte(data['anniversaire']),
      adresse: lireTexte(data['adresse']),
      codePostal: lireTexte(data['codePostal']),
      ville: lireTexte(data['ville']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'anniversaire': anniversaire,
      'adresse': adresse,
      'codePostal': codePostal,
      'ville': ville,
    };
  }
}
