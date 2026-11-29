import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// Élément individuel de la barre de navigation inférieure affichant une icône et un libellé.
class BottomNavItem extends StatelessWidget {
  /// Intitulé de l'onglet (ex. : "Accueil", "Historique").
  final String label;

  /// Icône affichée lorsque l'onglet est inactif.
  final IconData icon;

  /// Icône affichée lorsque l'onglet est actif.
  final IconData activeIcon;

  /// Indique si cet onglet correspond à la route actuellement affichée.
  final bool isActive;

  /// Action déclenchée lors du clic sur l'onglet.
  final VoidCallback onTap;

  /// Constructeur d'un élément de la barre de navigation du bas.
  const BottomNavItem({
    super.key,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Choix de la couleur selon que l'onglet est actif (vert sapin) ou inactif (gris-vert).
    final color = isActive ? AppTheme.primary : AppTheme.mutedForeground;

    // Zone cliquable avec effet d'ondulation arrondi.
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icône de l'onglet.
            Icon(
              isActive ? activeIcon : icon,
              size: 19,
              color: color,
            ),
            const SizedBox(height: 4),
            // Libellé de l'onglet en gras lorsqu'il est sélectionné.
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.sansStyle(
                fontSize: 9,
                height: 1.1,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

