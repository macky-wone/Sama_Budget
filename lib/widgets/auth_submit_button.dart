import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// Bouton principal en forme de pilule utilisé pour soumettre les formulaires d'authentification.
/// Se désactive et affiche un indicateur de chargement circulaire lorsque [isLoading] vaut `true`.
class AuthSubmitButton extends StatelessWidget {
  /// Texte affiché à l'intérieur du bouton.
  final String label;

  /// Action exécutée lors du clic sur le bouton.
  final VoidCallback? onPressed;

  /// Indique si une opération asynchrone est en cours (désactive le bouton et affiche un spinner).
  final bool isLoading;

  /// Constructeur du bouton de validation d'authentification.
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    // Conteneur prenant toute la largeur disponible avec une hauteur fixe de 49 pixels.
    return SizedBox(
      width: double.infinity,
      height: 49,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: AppTheme.primaryForeground,
          disabledBackgroundColor: AppTheme.primary.withValues(alpha: 0.65),
          disabledForegroundColor: AppTheme.primaryForeground,
          shape: const StadiumBorder(),
        ),
        // Si isLoading est vrai, on passe null pour désactiver les clics.
        onPressed: isLoading ? null : onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Affichage d'un indicateur de chargement circulaire pendant l'attente réseau simulée.
            if (isLoading) ...[
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.primaryForeground,
                ),
              ),
              const SizedBox(width: 10),
            ],
            // Libellé du bouton.
            Text(
              label,
              style: AppTheme.sansStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryForeground,
              ),
            ),
            // Flèche vers la droite affichée lorsque le bouton n'est pas en chargement.
            if (!isLoading) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppTheme.primaryForeground,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

