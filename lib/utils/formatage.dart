double lireNombre(Object? valeur) {
  if (valeur is num) return valeur.toDouble();
  return double.tryParse(valeur?.toString().replaceAll(',', '.') ?? '') ?? 0;
}

String lireTexte(Object? valeur) => valeur?.toString().trim() ?? '';

String formaterPrix(double prix) => '${prix.toStringAsFixed(2)} DH';

String formaterDate(DateTime date) {
  final jour = date.day.toString().padLeft(2, '0');
  final mois = date.month.toString().padLeft(2, '0');
  return '$jour/$mois/${date.year}';
}

DateTime? lireDate(String texte) {
  final morceaux = texte.split('/');
  if (morceaux.length != 3) return null;
  final jour = int.tryParse(morceaux[0]);
  final mois = int.tryParse(morceaux[1]);
  final annee = int.tryParse(morceaux[2]);
  if (jour == null || mois == null || annee == null) return null;
  final date = DateTime(annee, mois, jour);
  if (date.day != jour || date.month != mois) return null;
  return date;
}
