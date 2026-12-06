import '../models/vetement.dart';

List<String> categoriesDisponibles(Iterable<Vetement> vetements) {
  final categories = vetements
      .map((vetement) => vetement.categorie)
      .where((categorie) => categorie.isNotEmpty)
      .toSet()
      .toList();
  categories.sort();
  return categories;
}

List<Vetement> filtrerVetements(
  Iterable<Vetement> vetements, {
  String? categorie,
  String recherche = '',
}) {
  final texte = recherche.trim().toLowerCase();
  return vetements.where((vetement) {
    final bonneCategorie = categorie == null || vetement.categorie == categorie;
    final correspond = texte.isEmpty ||
        vetement.titre.toLowerCase().contains(texte) ||
        vetement.marque.toLowerCase().contains(texte);
    return bonneCategorie && correspond;
  }).toList();
}
