import 'package:flutter/material.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/configs/theme.dart';

/// Bandeau de conseil ou de synthèse sur fond vert sauge pâle,
/// utilisé sur l'écran d'accueil et sur l'écran des statistiques.
class InsightBanner extends StatelessWidget {
  /// Titre principal en gras du bandeau.
  final String title;

  /// Sous-titre explicatif affiché sous le titre.
  final String subtitle;

  /// Icône décorative optionnelle placée à gauche du texte.
  final IconData? leadingIcon;

  /// Action optionnelle déclenchée au clic sur le bandeau.
  final VoidCallback? onTap;

  /// Constructeur du bandeau d'information.
  const InsightBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.leadingIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Conteneur arrondi avec marges verticales et couleur vert sauge très pâle.
    return GlassContainer(
      margin: const EdgeInsets.only(top: 17, bottom: 24),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                // Affichage de l'icône de gauche si elle est renseignée.
                if (leadingIcon != null) ...[
                  SizedBox(
                    width: 31,
                    height: 31,
                    child: Icon(
                      leadingIcon,
                      size: 26,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 11),
                ],
                // Colonne contenant le titre et le message d'accompagnement.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTheme.sansStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: AppTheme.sansStyle(
                          fontSize: 10,
                          color: AppTheme.mutedForeground,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                // Chevron à droite affiché uniquement si le bandeau est cliquable.
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: AppTheme.sage,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

