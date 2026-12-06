import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/profil_utilisateur.dart';

class ProfilService {
  ProfilService({this._firestore});

  final FirebaseFirestore? _firestore;

  DocumentReference<Map<String, dynamic>> _document(String uid) =>
      (_firestore ?? FirebaseFirestore.instance).collection('users').doc(uid);

  Future<ProfilUtilisateur> charger(String uid) async {
    final snapshot = await _document(uid).get();
    return ProfilUtilisateur.fromMap(snapshot.data());
  }

  Future<void> sauvegarder(String uid, ProfilUtilisateur profil) async {
    await _document(uid).set(profil.toMap(), SetOptions(merge: true));
  }

  Future<void> creer({
    required String uid,
    required String nom,
    required String email,
  }) async {
    await _document(uid).set({
      'nom': nom,
      'email': email,
      'dateCreation': FieldValue.serverTimestamp(),
      ...const ProfilUtilisateur().toMap(),
    });
  }
}
