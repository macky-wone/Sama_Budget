/// États possibles d'un budget par catégorie selon la consommation du plafond.
enum BudgetStatus {
  /// Dépenses inférieures à 80 % du plafond.
  normal,

  /// Dépenses comprises entre 80 % et 100 % du plafond.
  warning,

  /// Dépenses strictement supérieures au plafond autorisé.
  danger,
}

