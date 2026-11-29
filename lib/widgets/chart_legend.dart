import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/widgets/spending_donut_chart.dart';

/// Légende en grille 2x2 associée au graphique en anneau des dépenses,
/// affichant pour chaque catégorie sa pastille de couleur, son nom et son pourcentage.
class ChartLegend extends StatelessWidget {
  /// Liste des 4 tranches du graphique à afficher en légende.
  final List<ChartSlice> slices;

  /// Total des dépenses permettant de calculer le pourcentage de chaque catégorie.
  final int totalExpense;

  /// Constructeur de la légende du graphique.
  const ChartLegend({
    super.key,
    required this.slices,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    // Grille de 2 lignes par 2 colonnes espacées de 12 pixels.
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Column(
        children: [
          // Première ligne : Logement et Alimentation.
          Row(
            children: [
              Expanded(
                child: _LegendItem(
                  slice: slices[0],
                  totalExpense: totalExpense,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LegendItem(
                  slice: slices[1],
                  totalExpense: totalExpense,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Deuxième ligne : Études et Autres.
          Row(
            children: [
              Expanded(
                child: _LegendItem(
                  slice: slices[2],
                  totalExpense: totalExpense,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LegendItem(
                  slice: slices[3],
                  totalExpense: totalExpense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Élément individuel de la légende affichant une puce ronde, le nom de la catégorie et sa part en %.
class _LegendItem extends StatelessWidget {
  final ChartSlice slice;
  final int totalExpense;

  const _LegendItem({
    required this.slice,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    // Calcul du pourcentage arrondi à l'entier le plus proche.
    final percent =
        totalExpense > 0 ? ((slice.value / totalExpense) * 100).round() : 0;

    return Row(
      children: [
        // Pastille circulaire de la couleur de la tranche.
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: slice.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        // Nom de la catégorie.
        Expanded(
          child: Text(
            slice.name,
            style: AppTheme.sansStyle(fontSize: 10),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // Pourcentage affiché en gras à droite.
        Text(
          '$percent %',
          style: AppTheme.sansStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

