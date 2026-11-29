import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/utils/formatters.dart';

/// Modèle immuable représentant les dépenses d'une tranche hebdomadaire du mois.
class WeeklyBarData {
  /// Libellé de la période (ex. : "1–7", "8–14", "15–21", "22–30").
  final String label;

  /// Montant total dépensé durant cette période en FCFA.
  final int value;

  /// Constructeur constant d'une barre hebdomadaire.
  const WeeklyBarData({
    required this.label,
    required this.value,
  });
}

/// Graphique en barres verticales illustrant l'évolution des dépenses par semaine.
class WeeklyBarChart extends StatelessWidget {
  /// Liste des 4 périodes hebdomadaires du mois à afficher.
  final List<WeeklyBarData> days;

  /// Constructeur du graphique en barres hebdomadaire.
  const WeeklyBarChart({
    super.key,
    required this.days,
  });

  @override
  Widget build(BuildContext context) {
    // Recherche de la valeur maximale pour proportionner la hauteur des barres.
    final maxVal = days.fold<int>(
      0,
      (prev, item) => item.value > prev ? item.value : prev,
    );

    return SizedBox(
      height: 180,
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(days.length, (index) {
            final item = days[index];
            // La troisième semaine ("15–21") est mise en valeur avec la couleur primaire.
            final isActive = index == 2;
            final ratio =
                maxVal > 0 ? (item.value / maxVal).clamp(0.0, 1.0) : 0.0;
            final barHeight =
                math.max(ratio * 130.0, item.value > 0 ? 8.0 : 2.0);

            // Info-bulle affichant le montant exact en FCFA lors d'un appui ou survol.
            return Tooltip(
              message: '${item.label} : ${formatMoney(item.value)}',
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Barre verticale aux coins supérieurs arrondis.
                  Container(
                    width: 34,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: isActive ? AppTheme.primary : AppTheme.sage,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Étiquette de la tranche de jours sous la barre.
                  Text(
                    item.label,
                    style: AppTheme.sansStyle(
                      fontSize: 10,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

