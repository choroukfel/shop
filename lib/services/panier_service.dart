import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/article_panier.dart';
import '../models/vetement.dart';

class PanierService {
  PanierService({this._firestore});

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> _panier(String uid) =>
      (_firestore ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(uid)
          .collection('cart');

  Stream<List<ArticlePanier>> observer(String uid) {
    return _panier(uid).snapshots().map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    ArticlePanier.fromMap(document.id, document.data()),
              )
              .toList(),
        );
  }

  Future<void> ajouter(String uid, Vetement vetement) async {
    await _panier(uid).add({
      ...ArticlePanier.depuisVetement(vetement).toMap(),
      'dateAjout': FieldValue.serverTimestamp(),
    });
  }

  Future<void> retirer(String uid, String articleId) async {
    await _panier(uid).doc(articleId).delete();
  }

  static double calculerTotal(Iterable<ArticlePanier> articles) {
    return articles.fold(0, (total, article) => total + article.prix);
  }
}
