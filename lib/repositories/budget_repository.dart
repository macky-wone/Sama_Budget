import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sama_budget/models/budget_limit.dart';

/// Dépôt (Repository) gérant la lecture, la création, la modification et la suppression
/// des plafonds de budgets par catégorie de l'utilisateur connecté dans Cloud Firestore.
/// Les budgets sont isolés par compte sous `users/{uid}/budgets/{budgetId}`.
class BudgetRepository {
  /// Constructeur recevant les instances de [FirebaseFirestore] et [FirebaseAuth].
  BudgetRepository(this._db, this._auth);

  /// Instance de Cloud Firestore utilisée pour accéder à la base de données.
  final FirebaseFirestore _db;

  /// Instance de Firebase Auth permettant de vérifier l'utilisateur connecté.
  final FirebaseAuth _auth;

  /// Retourne la sous-collection `users/{uid}/budgets` de l'utilisateur courant.
  /// Lève une [StateError] si aucun utilisateur n'est actuellement connecté.
  CollectionReference<Map<String, dynamic>> _userBudgetsCollection() {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Connexion obligatoire.');
    }
    return _db.collection('users').doc(user.uid).collection('budgets');
  }

  /// Écoute en temps réel la liste des budgets définis par l'utilisateur connecté.
  Stream<List<BudgetLimit>> watchBudgets() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value(const []);
    }

    final collection = _userBudgetsCollection();
    return collection
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(BudgetLimit.fromFirestore).toList(),
        )
        .handleError((Object error) {
          if (error is FirebaseException && error.code == 'permission-denied') {
            throw StateError('Action non autorisée');
          }
          throw error;
        });
  }

  /// Crée ou met à jour le plafond d'un budget pour une [category] donnée.
  /// Si [previousId] est fourni et diffère de la nouvelle catégorie, l'ancien document est remplacé.
  Future<void> saveBudget({
    required String category,
    required int limit,
    String? previousId,
  }) async {
    final collection = _userBudgetsCollection();
    final trimmedCategory = category.trim();
    final docId = trimmedCategory;

    final budget = BudgetLimit(
      id: docId,
      category: trimmedCategory,
      limit: limit,
    );

    try {
      if (previousId != null && previousId.isNotEmpty && previousId != docId) {
        final batch = _db.batch();
        batch.delete(collection.doc(previousId));
        batch.set(collection.doc(docId), budget.toMap());
        await batch.commit();
      } else {
        await collection.doc(docId).set(budget.toMap());
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw StateError('Action non autorisée');
      }
      rethrow;
    }
  }

  /// Supprime un plafond de budget identifié par son [id] (ou nom de catégorie).
  Future<void> deleteBudget(String id) async {
    final collection = _userBudgetsCollection();

    try {
      await collection.doc(id).delete();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw StateError('Action non autorisée');
      }
      rethrow;
    }
  }
}

