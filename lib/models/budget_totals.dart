/// Modèle immuable regroupant les totaux financiers calculés sur une liste d'opérations.
class BudgetTotals {
  /// Somme totale des revenus en FCFA.
  final int income;

  /// Somme totale des dépenses en FCFA (valeur positive).
  final int expense;

  /// Solde disponible en FCFA (revenus moins dépenses).
  final int balance;

  /// Constructeur constant des totaux budgétaires.
  const BudgetTotals({
    required this.income,
    required this.expense,
    required this.balance,
  });
}

