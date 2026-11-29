import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/models/budget_status.dart';
import 'package:sama_budget/models/operation.dart';
import 'package:sama_budget/utils/budget_calculs.dart';
import 'package:sama_budget/utils/formatters.dart';

/// Associe chaque nom de catégorie d'opération à une icône Material représentative.
IconData getCategoryIcon(String category) {
  switch (category) {
    case 'Alimentation':
      return Icons.restaurant_rounded;
    case 'Transport':
      return Icons.directions_bus_rounded;
    case 'Logement':
      return Icons.apartment_rounded;
    case 'Études':
    case 'Bourse':
      return Icons.school_rounded;
    case 'Loisirs':
      return Icons.coffee_rounded;
    case 'Santé':
    case 'Aide familiale':
      return Icons.favorite_border_rounded;
    case 'Salaire':
    case 'Petits boulots':
      return Icons.work_outline_rounded;
    case 'Téléphone et internet':
      return Icons.smartphone_rounded;
    default:
      return Icons.account_balance_wallet_outlined;
  }
}

/// Ligne de suivi d'un budget par catégorie affichant l'icône, le nom,
/// le montant dépensé sur le plafond, et une barre de progression colorée selon le seuil.
class BudgetRow extends StatelessWidget {
  /// Nom de la catégorie suivie.
  final String category;

  /// Plafond mensuel autorisé en FCFA.
  final int limit;

  /// Liste complète des opérations permettant de calculer le montant dépensé.
  final List<Operation> operations;

  /// Constructeur de la ligne de budget.
  const BudgetRow({
    super.key,
    required this.category,
    required this.limit,
    required this.operations,
  });

  @override
  Widget build(BuildContext context) {
    // Calcul du montant dépensé pour cette catégorie et détermination du statut d'alerte.
    final spent = spentForCategory(operations, category);
    final status = getBudgetStatus(spent, limit);
    final icon = getCategoryIcon(category);

    // Choix de la couleur de la barre de progression selon le seuil (normal, 80 %, dépassé).
    Color progressColor;
    switch (status) {
      case BudgetStatus.danger:
        progressColor = AppTheme.destructive;
        break;
      case BudgetStatus.warning:
        progressColor = AppTheme.warning;
        break;
      case BudgetStatus.normal:
        progressColor = AppTheme.sage;
        break;
    }

    // Calcul du ratio de progression borné entre 0.0 et 1.0 pour LinearProgressIndicator.
    final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête de la ligne : icône + nom de catégorie à gauche, "dépensé / plafond" à droite.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppTheme.paleSage,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      size: 15,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category,
                    style: AppTheme.sansStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              // Texte enrichi mettant le montant dépensé en gras devant le plafond total.
              RichText(
                text: TextSpan(
                  style: AppTheme.sansStyle(
                    fontSize: 9,
                    color: AppTheme.mutedForeground,
                  ),
                  children: [
                    TextSpan(
                      text: formatAmountOnly(spent),
                      style: AppTheme.sansStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.foreground,
                      ),
                    ),
                    TextSpan(text: ' / ${formatMoney(limit)}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          // Barre de progression horizontale aux extrémités arrondies.
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 5,
              backgroundColor: AppTheme.muted,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
        ],
      ),
    );
  }
}

