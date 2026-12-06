import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/vetement.dart';

class VetementService {
  VetementService({this._firestore});

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      (_firestore ?? FirebaseFirestore.instance).collection('clothes');

  Stream<List<Vetement>> observer() {
    return _collection.snapshots().map(
          (snapshot) => snapshot.docs
              .map((document) => Vetement.fromMap(document.id, document.data()))
              .toList(),
        );
  }

  Future<void> ajouter(Vetement vetement) async {
    await _collection.add({
      ...vetement.toMap(),
      'dateAjout': FieldValue.serverTimestamp(),
    });
  }
}
