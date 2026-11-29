import 'package:sama_budget/models/budget_status.dart';
import 'package:sama_budget/models/budget_totals.dart';
import 'package:sama_budget/models/operation.dart';

/// Calcule le total des revenus, le total des dépenses et le solde disponible
/// à partir d'une liste d'opérations financières.
BudgetTotals calculateTotals(List<Operation> operations) {
  int income = 0;
  int expense = 0;

  // On additionne séparément les montants positifs (revenus) et négatifs (dépenses).
  for (final op in operations) {
    if (op.amount > 0) {
      income += op.amount;
    } else if (op.amount < 0) {
      expense += -op.amount;
    }
  }

  // On retourne un objet immuable contenant les revenus, les dépenses et le solde net.
  return BudgetTotals(
    income: income,
    expense: expense,
    balance: income - expense,
  );
}

/// Calcule le montant total dépensé (en valeur positive) pour une catégorie précise.
int spentForCategory(List<Operation> operations, String category) {
  int total = 0;

  // On filtre les opérations de la catégorie demandée qui sont des dépenses (montant < 0).
  for (final op in operations) {
    if (op.category == category && op.amount < 0) {
      total += -op.amount;
    }
  }

  return total;
}

/// Détermine l'état d'alerte d'un budget en comparant le montant dépensé ([spent])
/// au plafond mensuel autorisé ([limit]).
BudgetStatus getBudgetStatus(int spent, int limit) {
  // Si le plafond est strictement dépassé, le budget passe en état critique (rouge).
  if (spent > limit) return BudgetStatus.danger;
  // Si les dépenses atteignent au moins 80 % du plafond, on déclenche un avertissement (orange).
  if (spent >= limit * 0.8) return BudgetStatus.warning;
  // Sinon, la consommation du budget reste normale (vert sauge).
  return BudgetStatus.normal;
}

