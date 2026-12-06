import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop/models/article_panier.dart';
import 'package:shop/models/profil_utilisateur.dart';
import 'package:shop/models/vetement.dart';
import 'package:shop/screens/ajouter_vetement_screen.dart';
import 'package:shop/screens/detail_screen.dart';
import 'package:shop/screens/home_screen.dart';
import 'package:shop/screens/login_screen.dart';
import 'package:shop/screens/register_screen.dart';
import 'package:shop/theme/app_theme.dart';

import 'fakes.dart';

const _vetement = Vetement(
  id: 'v1',
  titre: 'Veste en jean délavée oversize',
  categorie: 'Chaussures',
  marque: 'Tommy Hilfiger',
  taille: 'XXL',
  prix: 1299,
  imageUrl: '',
  description: 'Une veste intemporelle.',
);

Future<void> _afficherSurPetitEcran(WidgetTester tester, Widget ecran) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: construireTheme(), home: ecran));
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  group('Affichage sur petit écran sans débordement', () {
    testWidgets('login', (tester) async {
      await _afficherSurPetitEcran(tester, LoginScreen(authService: FakeAuthService()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('inscription', (tester) async {
      await _afficherSurPetitEcran(
        tester,
        RegisterScreen(
          authService: FakeAuthService(),
          profilService: FakeProfilService(const ProfilUtilisateur()),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('catalogue, panier et profil', (tester) async {
      final vetements = FakeVetementService();
      final panier = FakePanierService();
      await _afficherSurPetitEcran(
        tester,
        HomeScreen(
          uid: 'u1',
          email: 'utilisateur.avec.un.email.tres.long@fashionstore.com',
          authService: FakeAuthService(),
          panierService: panier,
          vetementService: vetements,
          profilService: FakeProfilService(const ProfilUtilisateur()),
        ),
      );

      vetements.controleur.add(const [_vetement, _vetement]);
      panier.controleur.add([
        ArticlePanier.fromMap('a1', {'nom': 'Pull en laine mérinos', 'taille': 'XL', 'prix': 45999}),
      ]);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Panier'));
      await tester.pumpAndSettle();
      expect(find.text('Pull en laine mérinos'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Mon profil'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('détail', (tester) async {
      await _afficherSurPetitEcran(
        tester,
        DetailScreen(vetement: _vetement, uid: 'u1', panierService: FakePanierService()),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('ajout de vêtement', (tester) async {
      await _afficherSurPetitEcran(
        tester,
        AjouterVetementScreen(
          vetementService: FakeVetementService(),
          classificationService: FakeClassificationService(),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
