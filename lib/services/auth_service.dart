import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({this._auth});

  final FirebaseAuth? _auth;

  FirebaseAuth get _instance => _auth ?? FirebaseAuth.instance;

  Stream<User?> get changements => _instance.authStateChanges();

  User? get utilisateurCourant => _instance.currentUser;

  Future<void> connecter({
    required String login,
    required String motDePasse,
  }) async {
    await _instance.signInWithEmailAndPassword(
      email: login,
      password: motDePasse,
    );
  }

  Future<User?> inscrire({
    required String email,
    required String motDePasse,
    required String nom,
  }) async {
    final credential = await _instance.createUserWithEmailAndPassword(
      email: email,
      password: motDePasse,
    );
    await credential.user?.updateDisplayName(nom);
    return credential.user;
  }

  Future<void> changerMotDePasse(String nouveauMotDePasse) async {
    await _instance.currentUser?.updatePassword(nouveauMotDePasse);
  }

  Future<void> deconnecter() => _instance.signOut();

  static String messageErreur(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Login ou mot de passe incorrect.';
      case 'invalid-email':
        return 'Le login doit être une adresse e-mail valide.';
      case 'user-disabled':
        return 'Ce compte a été désactivé.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';
      case 'network-request-failed':
        return 'Vérifiez votre connexion Internet.';
      case 'email-already-in-use':
        return 'Cette adresse e-mail est déjà utilisée.';
      case 'weak-password':
        return 'Le mot de passe doit contenir au moins 6 caractères.';
      case 'requires-recent-login':
        return 'Reconnectez-vous avant de changer votre mot de passe.';
      default:
        return 'Une erreur est survenue. Réessayez.';
    }
  }
}
