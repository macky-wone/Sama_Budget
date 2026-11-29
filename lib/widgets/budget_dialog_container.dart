import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/widgets/glass_container.dart';

/// Conteneur stylisé commun aux fenêtres modales de l'application
/// (Nouvelle opération, Mon compte et Mes alertes).
class BudgetDialogContainer extends StatelessWidget {
  /// Titre principal affiché en haut de la boîte de dialogue.
  final String title;

  /// Sous-titre descriptif affiché sous le titre.
  final String description;

  /// Contenu spécifique de la fenêtre modale.
  final Widget child;

  /// Constructeur du conteneur de fenêtre modale.
  const BudgetDialogContainer({
    super.key,
    required this.title,
    required this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Boîte de dialogue Material sur fond crème avec coins arrondis de 24 pixels.
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: GlassContainer(
          radius: 24,
          sigma: 30,
          whiteOpacity: 0.62,
          // Défilement vertical pour éviter tout débordement lorsque le clavier s'affiche.
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // En-tête de la modale : titre + description à gauche, bouton de fermeture à droite.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTheme.displayStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: AppTheme.sansStyle(
                            fontSize: 12,
                            color: AppTheme.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bouton 'X' permettant de fermer la boîte de dialogue.
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context).pop(),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Corps de la boîte de dialogue.
              child,
            ],
          ),
        ),
        ),
      ),
    );
  }
}

