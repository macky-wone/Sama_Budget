import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// Ligne individuelle affichée dans la fenêtre modale "Mes alertes".
class AlertRowItem extends StatelessWidget {
  /// Icône affichée à gauche de l'alerte.
  final IconData icon;

  /// Titre de l'alerte (ex. : nom de la catégorie de budget ou message d'encouragement).
  final String title;

  /// Texte détaillant l'état du budget (montant dépensé sur le plafond).
  final String subtitle;

  /// Constructeur d'une ligne d'alerte.
  const AlertRowItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    // Conteneur avec bordure inférieure fine séparant chaque alerte.
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icône illustrative en couleur vert sauge.
          Icon(
            icon,
            size: 20,
            color: AppTheme.sage,
          ),
          const SizedBox(width: 12),
          // Colonne contenant le titre en gras et le détail en dessous.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sansStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTheme.sansStyle(
                    fontSize: 11,
                    color: AppTheme.mutedForeground,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

