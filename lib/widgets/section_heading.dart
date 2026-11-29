import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// En-tête de section réutilisable affichant un titre à gauche et un bouton d'action
/// ou un widget complémentaire à droite.
class SectionHeading extends StatelessWidget {
  /// Titre principal de la section (ex. : "Mes budgets", "Dernières opérations").
  final String title;

  /// Texte du lien d'action à droite (par défaut "Tout voir").
  final String? actionLabel;

  /// Fonction appelée lors du clic sur le lien d'action.
  final VoidCallback? onActionTap;

  /// Widget personnalisé optionnel affiché à droite à la place du bouton d'action.
  final Widget? trailing;

  /// Constructeur de l'en-tête de section.
  const SectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    // Marge inférieure séparant l'en-tête du contenu de la section.
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Titre prenant l'espace disponible avec troncature si l'écran est très étroit.
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.displayStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Affichage soit du widget trailing personnalisé, soit du bouton de navigation.
          if (trailing != null)
            trailing!
          else if (onActionTap != null)
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onActionTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel ?? 'Tout voir',
                      style: AppTheme.sansStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: AppTheme.primary,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

