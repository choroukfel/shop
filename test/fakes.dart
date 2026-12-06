import 'dart:async';
import 'dart:typed_data';

import 'package:shop/models/article_panier.dart';
import 'package:shop/models/profil_utilisateur.dart';
import 'package:shop/models/vetement.dart';
import 'package:shop/services/auth_service.dart';
import 'package:shop/services/classification_service.dart';
import 'package:shop/services/panier_service.dart';
import 'package:shop/services/profil_service.dart';
import 'package:shop/services/vetement_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({this.erreur});

  final FirebaseAuthException? erreur;
  final connexions = <String>[];
  final motsDePasseChanges = <String>[];
  int deconnexions = 0;

  @override
  Stream<User?> get changements => const Stream.empty();

  @override
  User? get utilisateurCourant => null;

  @override
  Future<void> connecter({required String login, required String motDePasse}) async {
    connexions.add(login);
    if (erreur != null) throw erreur!;
  }

  @override
  Future<User?> inscrire({
    required String email,
    required String motDePasse,
    required String nom,
  }) async => null;

  @override
  Future<void> changerMotDePasse(String nouveauMotDePasse) async {
    motsDePasseChanges.add(nouveauMotDePasse);
  }

  @override
  Future<void> deconnecter() async => deconnexions++;
}

class FakePanierService implements PanierService {
  final controleur = StreamController<List<ArticlePanier>>.broadcast();
  final ajouts = <Vetement>[];
  final retraits = <String>[];

  @override
  Stream<List<ArticlePanier>> observer(String uid) => controleur.stream;

  @override
  Future<void> ajouter(String uid, Vetement vetement) async => ajouts.add(vetement);

  @override
  Future<void> retirer(String uid, String articleId) async => retraits.add(articleId);
}

class FakeProfilService implements ProfilService {
  FakeProfilService(this.profil);

  ProfilUtilisateur profil;
  final sauvegardes = <ProfilUtilisateur>[];

  @override
  Future<ProfilUtilisateur> charger(String uid) async => profil;

  @override
  Future<void> sauvegarder(String uid, ProfilUtilisateur profil) async {
    sauvegardes.add(profil);
  }

  @override
  Future<void> creer({
    required String uid,
    required String nom,
    required String email,
  }) async {}
}

class FakeVetementService implements VetementService {
  final controleur = StreamController<List<Vetement>>.broadcast();
  final ajouts = <Vetement>[];

  @override
  Stream<List<Vetement>> observer() => controleur.stream;

  @override
  Future<void> ajouter(Vetement vetement) async => ajouts.add(vetement);
}

class FakeClassificationService implements ClassificationService {
  @override
  Future<String> classifier(Uint8List image, String mimeType) async => 'Pantalon';
}
