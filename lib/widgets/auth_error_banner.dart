import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// Bandeau d'alerte affichant un message d'erreur dans les formulaires d'authentification.
class AuthErrorBanner extends StatelessWidget {
  /// Message d'erreur en français à présenter à l'utilisateur.
  final String message;

  /// Constructeur du bandeau d'erreur.
  const AuthErrorBanner({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    // Boîte aux coins arrondis avec un fond rouge très léger et un texte rouge brique.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: AppTheme.destructive.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: AppTheme.sansStyle(
          fontSize: 11,
          color: AppTheme.destructive,
          height: 1.55,
        ),
      ),
    );
  }
}

