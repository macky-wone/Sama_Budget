import 'package:cloud_firestore/cloud_firestore.dart';

/// Modèle immuable représentant une opération financière (revenu ou dépense).
class Operation {
  /// Identifiant unique de l'opération (identifiant du document Firestore).
  final String id;

  /// Libellé descriptif de l'opération (ex. : "Déjeuner au campus").
  final String label;

  /// Catégorie associée à l'opération (ex. : "Alimentation", "Bourse").
  final String category;

  /// Montant en FCFA (positif pour un revenu, négatif pour une dépense).
  final int amount;

  /// Moyen de paiement utilisé (ex. : "Wave", "Espèces").
  final String method;

  /// Date de réalisation de l'opération.
  final DateTime date;

  /// Constructeur constant pour garantir l'immuabilité du modèle.
  const Operation({
    required this.id,
    required this.label,
    required this.category,
    required this.amount,
    required this.method,
    required this.date,
  });

  /// Indique si l'opération correspond à un revenu (montant strictement positif).
  bool get isIncome => amount > 0;

  /// Indique si l'opération correspond à une dépense (montant strictement négatif).
  bool get isExpense => amount < 0;

  /// Type d'opération utilisé par l'application ('Revenu' ou 'Dépense').
  String get type => isIncome ? 'Revenu' : 'Dépense';

  /// Construit une instance de [Operation] à partir d'un document Firestore.
  /// Convertit le [Timestamp] Firestore en [DateTime] Dart et applique le signe du montant selon le type.
  factory Operation.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    // Récupération de la Map des champs du document (ou Map vide par défaut).
    final data = doc.data() ?? {};

    // Lecture du montant numérique stocké dans Firestore.
    final rawAmount = (data['amount'] as num?)?.toInt() ?? 0;

    // Lecture du type ('Dépense' ou 'Revenu') pour restituer le montant signé côté Dart.
    final rawType = (data['type'] ?? '').toString();
    final isExpenseType = rawType == 'Dépense' || rawType == 'depense';
    final signedAmount =
        (isExpenseType && rawAmount > 0) ? -rawAmount : rawAmount;

    // Conversion du champ date (Timestamp côté Firestore -> DateTime côté Dart).
    final rawDate = data['date'];
    final parsedDate =
        rawDate is Timestamp ? rawDate.toDate() : DateTime.now();

    return Operation(
      id: doc.id,
      label: (data['label'] ?? '').toString(),
      category: (data['category'] ?? '').toString(),
      amount: signedAmount,
      method: (data['method'] ?? '').toString(),
      date: parsedDate,
    );
  }

  /// Convertit l'opération en Map pour l'enregistrement dans Cloud Firestore.
  /// Le montant est stocké en valeur positive avec son [type], la [date] en [Timestamp],
  /// et `createdAt` utilise l'horodatage serveur de Firestore.
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'label': label.trim(),
      'category': category,
      'amount': amount.abs(),
      'method': method,
      'date': Timestamp.fromDate(date),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Crée une nouvelle instance de [Operation] en remplaçant uniquement les champs fournis.
  Operation copyWith({
    String? id,
    String? label,
    String? category,
    int? amount,
    String? method,
    DateTime? date,
  }) {
    return Operation(
      id: id ?? this.id,
      label: label ?? this.label,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      date: date ?? this.date,
    );
  }
}
