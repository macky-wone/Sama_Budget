import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/providers/budget_limits_provider.dart';
import 'package:sama_budget/providers/operations_provider.dart';
import 'package:sama_budget/utils/budget_calculs.dart';
import 'package:sama_budget/utils/formatters.dart';
import 'package:sama_budget/widgets/alert_row_item.dart';
import 'package:sama_budget/widgets/budget_dialog_container.dart';

/// Fenêtre modale "Mes alertes" listant les budgets ayant atteint au moins 80 %
/// de leur plafond mensuel ou l'ayant dépassé.
class AlertsDialog extends ConsumerWidget {
  /// Constructeur constant de la boîte de dialogue des alertes.
  const AlertsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observation du flux d'opérations Firestore et des plafonds de budgets depuis Riverpod.
    final operationsAsync = ref.watch(operationsProvider);
    final budgetLimits = ref.watch(budgetLimitsProvider);

    // Construction de la boîte de dialogue à l'aide du conteneur commun.
    return BudgetDialogContainer(
      title: 'Mes alertes',
      description: 'Le point sur vos budgets de novembre.',
      child: operationsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Impossible de charger les alertes : $error',
            textAlign: TextAlign.center,
            style: AppTheme.sansStyle(
              fontSize: 12,
              color: AppTheme.destructive,
            ),
          ),
        ),
        data: (operations) {
          // Filtrage des catégories dont les dépenses atteignent ou dépassent 80 % du plafond.
          final triggeredBudgets = budgetLimits.where((b) {
            final spent = spentForCategory(operations, b.category);
            return spent >= b.limit * 0.8;
          }).toList();

          return Column(
            children: [
              // Génération d'une ligne d'alerte pour chaque budget proche de sa limite ou dépassé.
              for (final b in triggeredBudgets)
                AlertRowItem(
                  icon: Icons.notifications_none_rounded,
                  title: b.category,
                  subtitle:
                      '${spentForCategory(operations, b.category) > b.limit ? 'Budget dépassé' : 'Vous approchez de votre limite'} · ${formatMoney(spentForCategory(operations, b.category))} sur ${formatMoney(b.limit)}',
                ),
              // Message positif permanent affiché en bas de la liste des alertes.
              AlertRowItem(
                icon: Icons.favorite_border_rounded,
                title: operations.isEmpty ? 'Aucune opération' : 'Un bon départ !',
                subtitle: operations.isEmpty
                    ? 'Ajoutez votre première opération pour suivre vos budgets.'
                    : 'Vos revenus couvrent vos dépenses ce mois-ci.',
              ),
            ],
          );
        },
      ),
    );
  }
}
