import 'package:cloud_firestore/cloud_firestore.dart';

/// Modèle immuable représentant un plafond de budget mensuel pour une catégorie.
class BudgetLimit {
  /// Identifiant unique du budget dans Firestore (par défaut le nom de la catégorie).
  final String id;

  /// Nom de la catégorie de dépense concernée (ex. : "Alimentation").
  final String category;

  /// Montant maximal prévu pour le mois en FCFA.
  final int limit;

  /// Constructeur constant du plafond de budget.
  const BudgetLimit({
    String? id,
    required this.category,
    required this.limit,
  }) : id = id ?? category;

  /// Construit une instance de [BudgetLimit] à partir d'un document Firestore.
  factory BudgetLimit.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final category = (data['category'] ?? doc.id).toString();
    final limit = (data['limit'] as num?)?.toInt() ?? 0;

    return BudgetLimit(
      id: doc.id,
      category: category,
      limit: limit,
    );
  }

  /// Convertit le plafond de budget en Map pour l'enregistrement dans Cloud Firestore.
  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'limit': limit,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Crée une copie immuable de ce plafond avec les valeurs modifiées.
  BudgetLimit copyWith({
    String? id,
    String? category,
    int? limit,
  }) {
    return BudgetLimit(
      id: id ?? this.id,
      category: category ?? this.category,
      limit: limit ?? this.limit,
    );
  }
}
