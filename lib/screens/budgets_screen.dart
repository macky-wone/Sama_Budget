import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/models/budget_limit.dart';
import 'package:sama_budget/models/operation.dart';
import 'package:sama_budget/providers/budget_limits_provider.dart';
import 'package:sama_budget/providers/operations_provider.dart';
import 'package:sama_budget/utils/budget_calculs.dart';
import 'package:sama_budget/utils/formatters.dart';
import 'package:sama_budget/widgets/budget_form_dialog.dart';
import 'package:sama_budget/widgets/budget_row.dart';
import 'package:sama_budget/widgets/section_heading.dart';

/// Écran de suivi et de paramétrage des budgets mensuels (global et par catégorie).
/// Permet à l'utilisateur de créer, modifier et supprimer librement ses propres budgets.
class BudgetsScreen extends ConsumerWidget {
  /// Constructeur constant de l'écran des budgets.
  const BudgetsScreen({super.key});

  /// Ouvre la boîte de dialogue d'ajout ou de modification d'un budget.
  void _openBudgetForm(
    BuildContext context, {
    BudgetLimit? budget,
    List<String> existingCategories = const [],
  }) {
    showDialog<bool>(
      context: context,
      builder: (context) => BudgetFormDialog(
        initialBudget: budget,
        existingCategories: existingCategories,
      ),
    );
  }

  /// Demande confirmation avant de supprimer un budget dans Firestore.
  Future<void> _confirmDeleteBudget(
    BuildContext context,
    WidgetRef ref,
    BudgetLimit budget,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Supprimer ce budget ?',
          style: AppTheme.displayStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Voulez-vous vraiment supprimer le budget "${budget.category}" (${formatMoney(budget.limit)}) ?',
          style: AppTheme.sansStyle(
            fontSize: 13,
            color: AppTheme.mutedForeground,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Annuler',
              style: AppTheme.sansStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.mutedForeground,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.destructive,
              foregroundColor: AppTheme.primaryForeground,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Supprimer',
              style: AppTheme.sansStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryForeground,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(budgetRepositoryProvider).deleteBudget(budget.id);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Suppression impossible : $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observation du flux d'opérations et du flux de budgets personnalisés depuis Firestore.
    final operationsAsync = ref.watch(operationsProvider);
    final budgetsAsync = ref.watch(budgetLimitsStreamProvider);
    final budgetLimits = ref.watch(budgetLimitsProvider);

    return operationsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Text(
          'Impossible de charger les budgets : $error',
          textAlign: TextAlign.center,
          style: AppTheme.sansStyle(
            fontSize: 13,
            color: AppTheme.destructive,
          ),
        ),
      ),
      data: (operations) {
        // Calcul du plafond global cumulé à partir des budgets paramétrés par l'utilisateur (0 si aucun budget).
        final totalLimit = budgetLimits.fold<int>(0, (s, b) => s + b.limit);
        final totalSpent = budgetLimits.fold<int>(
          0,
          (s, b) => s + spentForCategory(operations, b.category),
        );
        // Montant restant disponible sur l'enveloppe globale de budgets.
        final remaining = math.max(totalLimit - totalSpent, 0);
        // Ratio global de consommation compris entre 0.0 et 1.0.
        final totalProgress =
            totalLimit > 0 ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;
        final existingCategories =
            budgetLimits.map((b) => b.category).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En-tête avec titre et bouton d'ajout d'un budget.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mes budgets',
                        style: AppTheme.displayStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Paramétrez vos plafonds selon vos objectifs.',
                        style: AppTheme.sansStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: AppTheme.primaryForeground,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => _openBudgetForm(
                    context,
                    existingCategories: existingCategories,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: Text(
                    'Ajouter',
                    style: AppTheme.sansStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryForeground,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Carte verte récapitulant le budget global paramétré par l'utilisateur.
            GlassContainer(
              hero: true,
              radius: 24,
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Budget de novembre',
                    style: AppTheme.sansStyle(
                      fontSize: 12,
                      color: AppTheme.heroText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Montant restant global formaté en FCFA.
                  Text(
                    formatMoney(remaining),
                    style: AppTheme.displayStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryForeground,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Texte indiquant le plafond total défini par l'utilisateur ou invitant à en créer un.
                  Text(
                    budgetLimits.isEmpty
                        ? 'Aucun budget défini · Ajoutez vos catégories pour commencer'
                        : '${totalSpent > totalLimit ? 'Budget total dépassé' : 'encore disponibles'} sur ${formatMoney(totalLimit)}',
                    style: AppTheme.sansStyle(
                      fontSize: 11,
                      color: AppTheme.heroText,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Barre de progression globale du mois.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: totalProgress,
                      minHeight: 7,
                      backgroundColor: AppTheme.muted,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppTheme.sage),
                    ),
                  ),
                ],
              ),
            ),
            // En-tête de la liste détaillée par catégorie.
            SectionHeading(
              title: 'Par catégorie',
              trailing: Text(
                'Novembre 2026',
                style: AppTheme.sansStyle(
                  fontSize: 12,
                  color: AppTheme.mutedForeground,
                ),
              ),
            ),
            if (budgetsAsync.isLoading && budgetLimits.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (budgetLimits.isEmpty)
              GlassContainer(
                padding: const EdgeInsets.all(24),
                
                child: Column(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 32,
                      color: AppTheme.sage,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aucun budget configuré',
                      style: AppTheme.displayStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Définissez vous-même vos plafonds par catégorie (Alimentation, Transport, Logement…) pour suivre vos dépenses.',
                      textAlign: TextAlign.center,
                      style: AppTheme.sansStyle(
                        fontSize: 12,
                        color: AppTheme.mutedForeground,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.border),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => _openBudgetForm(context),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: Text(
                        'Créer mon premier budget',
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
            else
              // Génération d'une carte détaillée avec boutons Modifier / Supprimer pour chaque catégorie.
              for (final b in budgetLimits)
                _BudgetCategoryCard(
                  budget: b,
                  operations: operations,
                  onEdit: () => _openBudgetForm(
                    context,
                    budget: b,
                    existingCategories: existingCategories,
                  ),
                  onDelete: () => _confirmDeleteBudget(context, ref, b),
                ),
          ],
        );
      },
    );
  }
}

/// Carte individuelle affichant la progression d'une catégorie de budget,
/// le montant restant (ou le dépassement), le pourcentage consommé et les actions Modifier/Supprimer.
class _BudgetCategoryCard extends StatelessWidget {
  final BudgetLimit budget;
  final List<Operation> operations;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetCategoryCard({
    required this.budget,
    required this.operations,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Calcul du montant utilisé et du pourcentage consommé pour cette catégorie.
    final used = spentForCategory(operations, budget.category);
    final percent =
        budget.limit > 0 ? ((used / budget.limit) * 100).round() : 0;

    // Message d'aide selon que le plafond est dépassé, atteint ou encore disponible.
    String statusHint;
    if (used > budget.limit) {
      statusHint = 'Limite dépassée';
    } else if (used == budget.limit) {
      statusHint = 'Budget entièrement utilisé';
    } else {
      statusHint = '${formatMoney(budget.limit - used)} restants';
    }

    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      
      child: Column(
        children: [
          // Ligne principale avec icône, montants et barre de progression.
          BudgetRow(
            category: budget.category,
            limit: budget.limit,
            operations: operations,
          ),
          // Pied de carte affichant le reste disponible, le pourcentage et les boutons Modifier / Supprimer.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '$statusHint · $percent %',
                  style: AppTheme.sansStyle(
                    fontSize: 10,
                    color: AppTheme.mutedForeground,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: 'Modifier le budget ${budget.category}',
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onEdit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit_outlined,
                              size: 14,
                              color: AppTheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Modifier',
                              style: AppTheme.sansStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Semantics(
                    label: 'Supprimer le budget ${budget.category}',
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onDelete,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete_outline_rounded,
                              size: 14,
                              color: AppTheme.destructive,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Supprimer',
                              style: AppTheme.sansStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.destructive,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
