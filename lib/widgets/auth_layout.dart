import 'package:flutter/material.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/configs/theme.dart';

/// Mise en page commune aux écrans d'authentification (connexion, inscription,
/// mot de passe oublié et réinitialisation).
class AuthLayout extends StatelessWidget {
  /// Titre principal affiché en haut de la carte du formulaire.
  final String title;

  /// Texte descriptif affiché sous le titre.
  final String description;

  /// Contenu du formulaire ou message de confirmation.
  final Widget child;

  /// Pied de carte optionnel (ex. : lien vers l'inscription ou la connexion).
  final Widget? footer;

  /// Constructeur de la mise en page d'authentification.
  const AuthLayout({
    super.key,
    required this.title,
    required this.description,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    // Structure de page avec fond crème et zone sécurisée pour l'encoche du téléphone.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          // Limite la largeur maximale à 480 pixels pour conserver un rendu mobile centré.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            // Permet le défilement vertical lorsque le clavier virtuel s'ouvre.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 34, 22, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // En-tête de marque : icône pousse verte, nom SamaBudget et slogan.
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppTheme.floatingShadow,
                        ),
                        child: const Icon(
                          Icons.spa_outlined,
                          size: 25,
                          color: AppTheme.primaryForeground,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SamaBudget',
                            style: AppTheme.displayStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Chaque franc compte.',
                            style: AppTheme.sansStyle(
                              fontSize: 11,
                              color: AppTheme.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 38),
                  // Carte blanche contenant l'introduction et le formulaire enfant.
                  GlassContainer(
                    radius: 28,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sur-titre en capitales espacées.
                        Text(
                          'MON ESPACE',
                          style: AppTheme.sansStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.sage,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Titre principal de l'écran courant.
                        Text(
                          title,
                          style: AppTheme.displayStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w700,
                            height: 1.16,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Description explicative de l'écran courant.
                        Text(
                          description,
                          style: AppTheme.sansStyle(
                            fontSize: 12,
                            color: AppTheme.mutedForeground,
                            height: 1.65,
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Injection du formulaire ou du bloc de confirmation.
                        child,
                      ],
                    ),
                  ),
                  // Affichage conditionnel du lien de bas de page (connexion / inscription).
                  if (footer != null) ...[
                    const SizedBox(height: 24),
                    Center(child: footer!),
                  ],
                  const SizedBox(height: 28),
                  // Mention rassurante de confidentialité tout en bas de l'écran.
                  Text(
                    'Connexion sécurisée · Vos informations restent privées.',
                    textAlign: TextAlign.center,
                    style: AppTheme.sansStyle(
                      fontSize: 9,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
