import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// En-tête de période affichant le libellé "VUE D’ENSEMBLE" et le mois courant ("Novembre 2026").
class MonthLabel extends StatelessWidget {
  /// Constructeur constant de l'en-tête de mois.
  const MonthLabel({super.key});

  @override
  Widget build(BuildContext context) {
    // Espacement inférieur avant la carte du solde disponible.
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sur-titre à gauche en lettres capitales.
          Text(
            'VUE D’ENSEMBLE',
            style: AppTheme.sansStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppTheme.mutedForeground,
              letterSpacing: 0.4,
            ),
          ),
          // Mois actif à droite accompagné d'une petite flèche vers le bas.
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Novembre 2026',
                style: AppTheme.sansStyle(
                  fontSize: 10,
                  color: AppTheme.mutedForeground,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 13,
                color: AppTheme.mutedForeground,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

