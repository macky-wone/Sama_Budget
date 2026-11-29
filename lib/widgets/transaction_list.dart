import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/models/operation.dart';
import 'package:sama_budget/providers/operations_provider.dart';
import 'package:sama_budget/utils/formatters.dart';
import 'package:sama_budget/widgets/add_operation_dialog.dart';
import 'package:sama_budget/widgets/budget_row.dart';

/// Liste verticale d'opérations financières affichée sur l'écran d'accueil et dans l'historique,
/// avec possibilité de modifier ou de supprimer chaque opération.
class TransactionList extends ConsumerWidget {
  /// Opérations à afficher dans la liste.
  final List<Operation> operations;

  /// Constructeur de la liste d'opérations.
  const TransactionList({
    super.key,
    required this.operations,
  });

  void _openEditDialog(BuildContext context, Operation op) {
    showDialog<bool>(
      context: context,
      builder: (context) => AddOperationDialog(initialOperation: op),
    );
  }

  Future<void> _confirmDeleteOperation(
    BuildContext context,
    WidgetRef ref,
    Operation op,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Supprimer cette opération ?',
          style: AppTheme.displayStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Voulez-vous vraiment supprimer "${op.label}" (${formatMoney(op.amount.abs())}) ?',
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
        await ref.read(operationRepositoryProvider).deleteOperation(op.id);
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
    // Génération d'une colonne contenant chaque ligne d'opération séparée par une bordure fine.
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
      children: List.generate(operations.length, (index) {
        final op = operations[index];
        final isLast = index == operations.length - 1;
        final icon = getCategoryIcon(op.category);
        final isIncome = op.isIncome;

        return Container(
          constraints: const BoxConstraints(minHeight: 67),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            // On affiche une bordure inférieure sauf sur le dernier élément de la liste.
            border: isLast
                ? null
                : const Border(
                    bottom: BorderSide(color: AppTheme.border),
                  ),
          ),
          child: Row(
            children: [
              // Pastille carrée arrondie contenant l'icône de la catégorie.
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isIncome ? AppTheme.secondary : AppTheme.paleSage,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 11),
              // Colonne centrale : libellé de l'opération + catégorie et moyen de paiement.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      op.label,
                      style: AppTheme.sansStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${op.category}  ·  ${op.method}',
                      style: AppTheme.sansStyle(
                        fontSize: 9,
                        color: AppTheme.mutedForeground,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Colonne de droite : montant signé (+ ou −) et date relative ("Aujourd'hui", "Hier", etc.).
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncome ? '+' : '−'}${formatAmountOnly(op.amount.abs())}',
                    style: AppTheme.displayStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isIncome ? AppTheme.primary : AppTheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    formatOperationDate(op.date),
                    style: AppTheme.sansStyle(
                      fontSize: 9,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              // Menu d'actions permettant de modifier ou supprimer l'opération.
              PopupMenuButton<String>(
                tooltip: 'Actions',
                padding: EdgeInsets.zero,
                color: AppTheme.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 18,
                  color: AppTheme.mutedForeground,
                ),
                onSelected: (action) {
                  if (action == 'edit') {
                    _openEditDialog(context, op);
                  } else if (action == 'delete') {
                    _confirmDeleteOperation(context, ref, op);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Modifier',
                          style: AppTheme.sansStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: AppTheme.destructive,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Supprimer',
                          style: AppTheme.sansStyle(
                            fontSize: 12,
                            color: AppTheme.destructive,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    ),
    );
  }
}
