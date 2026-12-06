import 'package:shop/models/article_panier.dart';
import 'package:shop/models/profil_utilisateur.dart';
import 'package:shop/models/vetement.dart';
import 'package:shop/services/classification_service.dart';
import 'package:shop/services/panier_service.dart';
import 'package:shop/utils/filtrage.dart';
import 'package:shop/utils/formatage.dart';
import 'package:shop/widgets/vetement_image.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Vetement', () {
    test('se construit depuis Firestore avec un prix numérique ou texte', () {
      final numerique = Vetement.fromMap('a', {'nom': 'Jean', 'prix': 199});
      final texte = Vetement.fromMap('b', {'nom': 'Short', 'prix': '89,50'});

      expect(numerique.id, 'a');
      expect(numerique.titre, 'Jean');
      expect(numerique.prix, 199.0);
      expect(texte.prix, 89.5);
      expect(texte.categorie, '');
    });

    test('tolère les erreurs de saisie de la console Firebase', () {
      final vetement = Vetement.fromMap('c', {
        'nom ': 'Pull Col V ',
        'Categorie': 'Pull',
        'marque ': 'Nike',
        'Taille ': 'XL\n',
        'prix ': 299,
        'image': 'data:image/png;base64,AQID',
      });

      expect(vetement.titre, 'Pull Col V');
      expect(vetement.categorie, 'Pull');
      expect(vetement.marque, 'Nike');
      expect(vetement.taille, 'XL');
      expect(vetement.prix, 299);
      expect(vetement.imageUrl, 'data:image/png;base64,AQID');
      expect(Vetement.fromMap('d', {'ImageURL': 'https://a.com/b.png'}).imageUrl, 'https://a.com/b.png');
      final minuscules = Vetement.fromMap('e', {'categorie': 'haut ', 'marque': 'zara'});
      expect(minuscules.categorie, 'Haut');
      expect(minuscules.marque, 'Zara');
      expect(Vetement.fromMap('f', {'marque': "Levi's"}).marque, "Levi's");
    });

    test('toMap puis fromMap conserve les données', () {
      const vetement = Vetement(
        titre: 'Veste',
        categorie: 'Veste',
        marque: 'Zara',
        taille: 'L',
        prix: 499,
        imageUrl: 'https://exemple.com/veste.png',
      );

      final copie = Vetement.fromMap('x', vetement.toMap());

      expect(copie.titre, vetement.titre);
      expect(copie.categorie, vetement.categorie);
      expect(copie.marque, vetement.marque);
      expect(copie.taille, vetement.taille);
      expect(copie.prix, vetement.prix);
      expect(copie.imageUrl, vetement.imageUrl);
    });
  });

  group('Panier', () {
    test("un article reprend les informations du vêtement", () {
      const vetement = Vetement(
        id: 'v1',
        titre: 'Robe',
        categorie: 'Robe',
        marque: 'Mango',
        taille: 'S',
        prix: 399,
        imageUrl: '',
      );

      final article = ArticlePanier.depuisVetement(vetement);

      expect(article.vetementId, 'v1');
      expect(article.titre, 'Robe');
      expect(article.taille, 'S');
      expect(article.prix, 399);
    });

    test('le total est la somme des prix', () {
      final articles = [
        ArticlePanier.fromMap('1', {'nom': 'A', 'prix': 100.5}),
        ArticlePanier.fromMap('2', {'nom': 'B', 'prix': 20}),
      ];

      expect(PanierService.calculerTotal(articles), 120.5);
      expect(PanierService.calculerTotal([]), 0);
    });
  });

  test('ProfilUtilisateur gère un document absent', () {
    final profil = ProfilUtilisateur.fromMap(null);
    expect(profil.ville, '');
    expect(ProfilUtilisateur.fromMap({'ville': 'Nice'}).ville, 'Nice');
  });

  group('Formatage', () {
    test('formate un prix', () {
      expect(formaterPrix(12), '12.00 DH');
    });

    test('lit et écrit une date JJ/MM/AAAA', () {
      expect(formaterDate(DateTime(1993, 12, 2)), '02/12/1993');
      expect(lireDate('12/12/1993'), DateTime(1993, 12, 12));
      expect(lireDate('31/02/2000'), isNull);
      expect(lireDate('abc'), isNull);
    });
  });

  group('Classification IA', () {
    test('extrait la catégorie depuis la réponse JSON', () {
      expect(ClassificationService.extraireCategorie('{"categorie": "Short"}'), 'Short');
      expect(ClassificationService.extraireCategorie('"Robe"'), 'Robe');
    });

    test('accepte une réponse texte libre', () {
      expect(ClassificationService.extraireCategorie('pantalon'), 'Pantalon');
      expect(ClassificationService.extraireCategorie('Il s\'agit d\'une Veste.'), 'Veste');
    });

    test('renvoie Autre si la réponse est inconnue ou vide', () {
      expect(ClassificationService.extraireCategorie(null), 'Autre');
      expect(ClassificationService.extraireCategorie(''), 'Autre');
      expect(ClassificationService.extraireCategorie('voiture'), 'Autre');
    });
  });

  test('décode une image base64 stockée en data URI', () {
    expect(VetementImage.decoderDataUri('data:image/png;base64,AQID'), [1, 2, 3]);
    expect(VetementImage.decoderDataUri('data:image/png;base64,%%%'), isNull);
    expect(VetementImage.decoderDataUri('https://exemple.com/a.png'), isNull);
  });

  group('Filtrage du catalogue', () {
    const vetements = [
      Vetement(titre: 'Jean slim', categorie: 'Pantalon', marque: 'Levis', taille: 'M', prix: 300, imageUrl: ''),
      Vetement(titre: 'T-shirt', categorie: 'Haut', marque: 'Nike', taille: 'L', prix: 150, imageUrl: ''),
      Vetement(titre: 'Chino', categorie: 'Pantalon', marque: 'Zara', taille: 'S', prix: 250, imageUrl: ''),
      Vetement(titre: 'Sans catégorie', categorie: '', marque: 'X', taille: 'M', prix: 10, imageUrl: ''),
    ];

    test('liste les catégories présentes, triées et sans doublon', () {
      expect(categoriesDisponibles(vetements), ['Haut', 'Pantalon']);
    });

    test('filtre par catégorie', () {
      expect(filtrerVetements(vetements, categorie: 'Pantalon').map((v) => v.titre), ['Jean slim', 'Chino']);
      expect(filtrerVetements(vetements).length, 4);
    });

    test('recherche dans le titre et la marque sans tenir compte de la casse', () {
      expect(filtrerVetements(vetements, recherche: 'NIKE').single.titre, 'T-shirt');
      expect(filtrerVetements(vetements, recherche: ' chino ').single.titre, 'Chino');
      expect(filtrerVetements(vetements, categorie: 'Haut', recherche: 'zara'), isEmpty);
    });
  });
}
