import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/providers/budget_limits_provider.dart';
import 'package:sama_budget/providers/operations_provider.dart';
import 'package:sama_budget/utils/budget_calculs.dart';
import 'package:sama_budget/widgets/balance_card.dart';
import 'package:sama_budget/widgets/budget_row.dart';
import 'package:sama_budget/widgets/insight_banner.dart';
import 'package:sama_budget/widgets/month_label.dart';
import 'package:sama_budget/widgets/section_heading.dart';
import 'package:sama_budget/widgets/transaction_list.dart';

/// Écran d'accueil (tableau de bord principal) présentant le solde disponible,
/// un aperçu des budgets principaux et les quatre dernières opérations.
class HomeScreen extends ConsumerWidget {
  /// Constructeur constant de l'écran d'accueil.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observation du flux temps réel des opérations Firestore et des plafonds de budgets.
    final operationsAsync = ref.watch(operationsProvider);
    final budgetLimits = ref.watch(budgetLimitsProvider);

    // Sélection des trois premiers budgets configurés par l'utilisateur pour l'aperçu d'accueil.
    final homeBudgets = budgetLimits.take(3).toList();

    // Gestion des trois états de l'AsyncValue (chargement, erreur, données).
    return operationsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Text(
          'Impossible de charger les opérations : $error',
          textAlign: TextAlign.center,
          style: AppTheme.sansStyle(
            fontSize: 13,
            color: AppTheme.destructive,
          ),
        ),
      ),
      data: (operations) {
        // Calcul des totaux globaux (revenus, dépenses et solde disponible ; 0 si liste vide).
        final total = calculateTotals(operations);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En-tête de période ("VUE D'ENSEMBLE" / "Novembre 2026").
            const MonthLabel(),
            // Carte verte principale affichant le solde, les revenus et les dépenses.
            BalanceCard(
              balance: total.balance,
              income: total.income,
              expense: total.expense,
            ),
            // Bandeau d'encouragement cliquable menant vers l'écran des statistiques ('/statistiques').
            InsightBanner(
              leadingIcon: Icons.spa_outlined,
              title: 'Vous gardez le cap !',
              subtitle: 'Vos dépenses restent sous vos revenus.',
              onTap: () => context.go('/statistiques'),
            ),
            // En-tête de la section des budgets avec lien de navigation vers '/budgets'.
            SectionHeading(
              title: 'Mes budgets',
              actionLabel: budgetLimits.isEmpty ? 'Configurer' : 'Voir tout',
              onActionTap: () => context.go('/budgets'),
            ),
            // Carte blanche regroupant les barres de progression des budgets principaux (ou invitation à paramétrer).
            GlassContainer(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.fromLTRB(16, 17, 16, 6),
              
              child: homeBudgets.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Aucun budget paramétré pour le moment.',
                              style: AppTheme.sansStyle(
                                fontSize: 12,
                                color: AppTheme.mutedForeground,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/budgets'),
                            child: Text(
                              'Créer',
                              style: AppTheme.sansStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        for (final b in homeBudgets)
                          BudgetRow(
                            category: b.category,
                            limit: b.limit,
                            operations: operations,
                          ),
                      ],
                    ),
            ),
            // En-tête de la section des opérations récentes avec lien vers '/historique'.
            SectionHeading(
              title: 'Dernières opérations',
              actionLabel: 'Tout voir',
              onActionTap: () => context.go('/historique'),
            ),
            // Gestion du cas liste vide (nouveau compte) ou affichage des 4 dernières opérations.
            if (operations.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Aucune opération',
                  textAlign: TextAlign.center,
                  style: AppTheme.sansStyle(
                    fontSize: 13,
                    color: AppTheme.mutedForeground,
                  ),
                ),
              )
            else
              TransactionList(
                operations: operations.take(4).toList(),
              ),
          ],
        );
      },
    );
  }
}
