import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sama_budget/models/operation.dart';

/// Dépôt (Repository) gérant la lecture, l'ajout et la suppression des opérations
/// financières de l'utilisateur connecté dans Cloud Firestore.
/// Les opérations sont isolées par compte sous `users/{uid}/operations/{operationId}`.
class OperationRepository {
  /// Constructeur recevant les instances de [FirebaseFirestore] et [FirebaseAuth].
  OperationRepository(this._db, this._auth);

  /// Instance de Cloud Firestore utilisée pour accéder à la base de données.
  final FirebaseFirestore _db;

  /// Instance de Firebase Auth permettant de vérifier l'utilisateur connecté.
  final FirebaseAuth _auth;

  /// Retourne la sous-collection `users/{uid}/operations` de l'utilisateur courant.
  /// Lève une [StateError] si aucun utilisateur n'est actuellement connecté.
  CollectionReference<Map<String, dynamic>> _userOperationsCollection() {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Connexion obligatoire.');
    }
    return _db.collection('users').doc(user.uid).collection('operations');
  }

  /// Écoute en temps réel la liste des opérations de l'utilisateur connecté,
  /// triée par date d'opération décroissante.
  Stream<List<Operation>> watchOperations() {
    // Vérifie qu'un utilisateur est bien connecté avant d'ouvrir le flux.
    final collection = _userOperationsCollection();

    return collection
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(Operation.fromFirestore).toList(),
        )
        .handleError((Object error) {
          // Traduction de l'erreur Firestore permission-denied en message français explicite.
          if (error is FirebaseException && error.code == 'permission-denied') {
            throw StateError('Action non autorisée');
          }
          throw error;
        });
  }

  /// Enregistre une nouvelle opération financière dans `users/{uid}/operations/{operationId}`.
  Future<void> addOperation({
    required String label,
    required int amount,
    required String category,
    required String method,
    required DateTime date,
  }) async {
    // Vérifie qu'un utilisateur est connecté et récupère sa sous-collection privée.
    final collection = _userOperationsCollection();
    final docRef = collection.doc();

    // Construction du modèle Operation avant conversion en Map Firestore.
    final operation = Operation(
      id: docRef.id,
      label: label.trim(),
      category: category,
      amount: amount,
      method: method,
      date: date,
    );

    try {
      await docRef.set(operation.toMap());
    } on FirebaseException catch (e) {
      // Traduction du refus des règles de sécurité Firestore.
      if (e.code == 'permission-denied') {
        throw StateError('Action non autorisée');
      }
      rethrow;
    }
  }

  /// Met à jour une opération financière existante identifiée par [id] dans `users/{uid}/operations/{id}`.
  Future<void> updateOperation({
    required String id,
    required String label,
    required int amount,
    required String category,
    required String method,
    required DateTime date,
  }) async {
    final collection = _userOperationsCollection();
    final docRef = collection.doc(id);

    final operation = Operation(
      id: id,
      label: label.trim(),
      category: category,
      amount: amount,
      method: method,
      date: date,
    );

    try {
      await docRef.set(operation.toMap());
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw StateError('Action non autorisée');
      }
      rethrow;
    }
  }

  /// Supprime une opération existante identifiée par [id] dans `users/{uid}/operations/{id}`.
  Future<void> deleteOperation(String id) async {
    // Vérifie qu'un utilisateur est connecté avant la suppression.
    final collection = _userOperationsCollection();

    try {
      await collection.doc(id).delete();
    } on FirebaseException catch (e) {
      // Traduction du refus des règles de sécurité Firestore.
      if (e.code == 'permission-denied') {
        throw StateError('Action non autorisée');
      }
      rethrow;
    }
  }
}

