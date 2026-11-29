import 'package:flutter_test/flutter_test.dart';
import 'package:sama_budget/models/budget_limit.dart';
import 'package:sama_budget/models/budget_status.dart';
import 'package:sama_budget/models/operation.dart';
import 'package:sama_budget/utils/budget_calculs.dart';

/// Tests unitaires vérifiant les fonctions de calcul budgétaire ([calculateTotals],
/// [spentForCategory] et [getBudgetStatus]) ainsi que le modèle [BudgetLimit] sans dépendre de Firebase.
void main() {
  // Liste d'opérations de test couvrant revenus et dépenses dans différentes catégories.
  final sampleOperations = [
    Operation(
      id: 'op-1',
      label: 'Bourse du mois',
      category: 'Bourse',
      amount: 65000,
      method: 'Banque',
      date: DateTime(2026, 11, 16),
    ),
    Operation(
      id: 'op-2',
      label: 'Déjeuner au campus',
      category: 'Alimentation',
      amount: -1500,
      method: 'Wave',
      date: DateTime(2026, 11, 16),
    ),
    Operation(
      id: 'op-3',
      label: 'Courses de la semaine',
      category: 'Alimentation',
      amount: -11000,
      method: 'Wave',
      date: DateTime(2026, 11, 14),
    ),
    Operation(
      id: 'op-4',
      label: 'Trajet en taxi',
      category: 'Transport',
      amount: -2500,
      method: 'Espèces',
      date: DateTime(2026, 11, 15),
    ),
  ];

  test('calculateTotals retourne 0 pour une liste vide (nouveau compte)', () {
    final totals = calculateTotals(const []);

    expect(totals.income, 0);
    expect(totals.expense, 0);
    expect(totals.balance, 0);
  });

  test('calculateTotals calcule correctement les revenus, dépenses et le solde',
      () {
    // Exécution du calcul global sur les opérations d'exemple.
    final totals = calculateTotals(sampleOperations);

    // Vérification : 65 000 de revenus, 15 000 de dépenses (1500 + 11000 + 2500), solde de 50 000.
    expect(totals.income, 65000);
    expect(totals.expense, 15000);
    expect(totals.balance, 50000);
  });

  test('spentForCategory additionne uniquement les dépenses de la catégorie ciblée',
      () {
    // Vérification du cumul par catégorie.
    expect(spentForCategory(sampleOperations, 'Alimentation'), 12500);
    expect(spentForCategory(sampleOperations, 'Transport'), 2500);
    expect(spentForCategory(sampleOperations, 'Logement'), 0);
  });

  test('getBudgetStatus retourne normal, warning dès 80 % et danger au-delà de 100 %',
      () {
    // Moins de 80 % du plafond (10 000 sur 30 000) -> normal.
    expect(getBudgetStatus(10000, 30000), BudgetStatus.normal);

    // Exactement 80 % du plafond (24 000 sur 30 000) -> warning.
    expect(getBudgetStatus(24000, 30000), BudgetStatus.warning);

    // Dépassement du plafond (31 000 sur 30 000) -> danger.
    expect(getBudgetStatus(31000, 30000), BudgetStatus.danger);
  });

  test('BudgetLimit gère correctement son identifiant et copyWith', () {
    const budget = BudgetLimit(category: 'Alimentation', limit: 35000);
    expect(budget.id, 'Alimentation');
    expect(budget.category, 'Alimentation');
    expect(budget.limit, 35000);

    final updated = budget.copyWith(limit: 40000);
    expect(updated.id, 'Alimentation');
    expect(updated.limit, 40000);
  });
}
