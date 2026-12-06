import 'package:shop/models/article_panier.dart';
import 'package:shop/models/profil_utilisateur.dart';
import 'package:shop/models/vetement.dart';
import 'package:shop/screens/ajouter_vetement_screen.dart';
import 'package:shop/screens/detail_screen.dart';
import 'package:shop/screens/home_screen.dart';
import 'package:shop/screens/login_screen.dart';
import 'package:shop/screens/panier_screen.dart';
import 'package:shop/screens/profil_screen.dart';
import 'package:shop/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

Widget _application(Widget ecran) {
  return MaterialApp(theme: construireTheme(), home: ecran);
}

Widget _avecScaffold(Widget contenu) => Scaffold(body: contenu);

void main() {
  group('US#1 Login', () {
    testWidgets("affiche le nom de l'application, Login, Password et Se connecter", (tester) async {
      await tester.pumpWidget(_application(LoginScreen(authService: FakeAuthService())));

      expect(find.text(nomApplication), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Se connecter'), findsOneWidget);

      final password = tester.widget<TextField>(find.byKey(const Key('champPassword')));
      expect(password.obscureText, isTrue);
    });

    testWidgets("reste fonctionnelle quand les champs sont vides", (tester) async {
      final auth = FakeAuthService();
      await tester.pumpWidget(_application(LoginScreen(authService: auth)));

      await tester.tap(find.text('Se connecter'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(auth.connexions, isEmpty);
      expect(find.text('Veuillez saisir votre login et votre mot de passe.'), findsOneWidget);
    });

    testWidgets("affiche une erreur si l'utilisateur n'existe pas", (tester) async {
      final auth = FakeAuthService(erreur: FirebaseAuthException(code: 'invalid-credential'));
      await tester.pumpWidget(_application(LoginScreen(authService: auth)));

      await tester.enterText(find.byKey(const Key('champLogin')), 'inconnu@test.com');
      await tester.enterText(find.byKey(const Key('champPassword')), 'mauvais');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(auth.connexions, ['inconnu@test.com']);
      expect(find.text('Login ou mot de passe incorrect.'), findsOneWidget);
      expect(find.text('Se connecter'), findsOneWidget);
    });
  });

  group('US#2 Liste des vêtements', () {
    testWidgets('navigation, filtres, recherche, badge du panier et ouverture du détail', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final vetements = FakeVetementService();
      final panier = FakePanierService();
      await tester.pumpWidget(
        _application(
          HomeScreen(
            uid: 'u1',
            email: 'user1@test.com',
            authService: FakeAuthService(),
            panierService: panier,
            vetementService: vetements,
            profilService: FakeProfilService(const ProfilUtilisateur()),
          ),
        ),
      );

      expect(find.text('Acheter'), findsOneWidget);
      expect(find.text('Panier'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      final barre = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(barre.currentIndex, 0);
      expect(barre.selectedItemColor, isNot(barre.unselectedItemColor));

      vetements.controleur.add(const [
        Vetement(id: '1', titre: 'Jean slim', categorie: 'Pantalon', marque: 'Levis', taille: 'M', prix: 300, imageUrl: ''),
        Vetement(id: '2', titre: 'T-shirt blanc', categorie: 'Haut', marque: 'Nike', taille: 'L', prix: 150, imageUrl: ''),
      ]);
      panier.controleur.add([
        ArticlePanier.fromMap('a1', {'nom': 'Short', 'taille': 'L', 'prix': 100}),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Jean slim'), findsOneWidget);
      expect(find.text('Taille : M'), findsOneWidget);
      expect(find.text('300.00 DH'), findsOneWidget);
      expect(find.text('T-shirt blanc'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('1')),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Haut'));
      await tester.pumpAndSettle();
      expect(find.text('Jean slim'), findsNothing);
      expect(find.text('T-shirt blanc'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Tous'));
      await tester.enterText(find.byKey(const Key('champRecherche')), 'levis');
      await tester.pumpAndSettle();
      expect(find.text('Jean slim'), findsOneWidget);
      expect(find.text('T-shirt blanc'), findsNothing);

      await tester.tap(find.text('Jean slim'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailScreen), findsOneWidget);
      expect(find.text('Ajouter au panier'), findsOneWidget);
    });
  });

  group('US#3 Détail', () {
    const vetement = Vetement(
      id: 'v1',
      titre: 'Jean slim',
      categorie: 'Pantalon',
      marque: "Levi's",
      taille: 'M',
      prix: 349,
      imageUrl: '',
    );

    testWidgets('affiche toutes les informations et ajoute au panier', (tester) async {
      final panier = FakePanierService();
      await tester.pumpWidget(
        _application(DetailScreen(vetement: vetement, uid: 'u1', panierService: panier)),
      );

      expect(find.text('Jean slim'), findsWidgets);
      expect(find.text('Pantalon'), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
      expect(find.text("Levi's"), findsOneWidget);
      expect(find.text('349.00 DH'), findsOneWidget);
      expect(find.text('Retour'), findsOneWidget);

      await tester.tap(find.text('Ajouter au panier'));
      await tester.pump();

      expect(panier.ajouts.single.id, 'v1');
    });
  });

  group('US#4 Panier', () {
    testWidgets('affiche les articles, le total et retire un article', (tester) async {
      final panier = FakePanierService();
      await tester.pumpWidget(
        _application(_avecScaffold(PanierScreen(uid: 'u1', panierService: panier))),
      );

      panier.controleur.add([
        ArticlePanier.fromMap('a1', {'nom': 'Short', 'taille': 'L', 'prix': 100}),
        ArticlePanier.fromMap('a2', {'nom': 'Haut', 'taille': 'S', 'prix': 20.5}),
      ]);
      await tester.pump();

      expect(find.text('Short'), findsOneWidget);
      expect(find.text('Taille : L'), findsOneWidget);
      expect(find.text('120.50 DH'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNWidgets(2));

      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pump();

      expect(panier.retraits, ['a1']);
    });
  });

  group('US#5 Profil', () {
    testWidgets('charge, filtre le code postal, valide et déconnecte', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final auth = FakeAuthService();
      final profilService = FakeProfilService(
        const ProfilUtilisateur(adresse: 'Promenade des anglais', ville: 'Nice'),
      );
      await tester.pumpWidget(
        _application(
          _avecScaffold(
            ProfilScreen(
              uid: 'u1',
              email: 'user1@test.com',
              authService: auth,
              profilService: profilService,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final login = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('champLoginProfil')),
          matching: find.byType(TextField),
        ),
      );
      expect(login.readOnly, isTrue);
      expect(find.text('Promenade des anglais'), findsOneWidget);

      final password = tester.widget<TextField>(find.byKey(const Key('champPasswordProfil')));
      expect(password.obscureText, isTrue);

      await tester.enterText(find.byKey(const Key('champCodePostal')), '06a0b00');
      expect(find.text('06000'), findsOneWidget);

      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();
      expect(profilService.sauvegardes.single.codePostal, '06000');
      expect(profilService.sauvegardes.single.ville, 'Nice');
      expect(auth.motsDePasseChanges, isEmpty);

      expect(find.text('Ajouter un vêtement'), findsOneWidget);

      await tester.tap(find.text('Se déconnecter'));
      await tester.pumpAndSettle();
      expect(auth.deconnexions, 1);
    });
  });

  group('US#6 Ajout de vêtement', () {
    testWidgets('le prix accepte uniquement des chiffres et la catégorie est non éditable', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final service = FakeVetementService();
      await tester.pumpWidget(
        _application(
          AjouterVetementScreen(
            vetementService: service,
            classificationService: FakeClassificationService(),
          ),
        ),
      );

      final categorie = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('champCategorie')),
          matching: find.byType(TextField),
        ),
      );
      expect(categorie.readOnly, isTrue);

      await tester.enterText(find.byKey(const Key('champPrix')), '12a5,0');
      expect(find.text('1250'), findsOneWidget);

      await tester.tap(find.text('Valider'));
      await tester.pump();

      expect(find.text('Veuillez choisir une image.'), findsOneWidget);
      expect(service.ajouts, isEmpty);
    });
  });
}
