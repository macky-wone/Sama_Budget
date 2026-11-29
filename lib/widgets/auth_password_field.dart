import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// Champ de saisie de mot de passe avec bouton pour afficher/masquer le texte
/// et validation d'une longueur minimale de 6 caractères (exigence de Firebase Authentication).
class AuthPasswordField extends StatefulWidget {
  /// Contrôleur permettant de récupérer le mot de passe saisi.
  final TextEditingController controller;

  /// Intitulé affiché au-dessus du champ.
  final String label;

  /// Texte indicatif affiché lorsque le champ est vide.
  final String placeholder;

  /// Fonction de validation personnalisée optionnelle.
  final String? Function(String?)? validator;

  /// Constructeur du champ mot de passe.
  const AuthPasswordField({
    super.key,
    required this.controller,
    this.label = 'Mot de passe',
    this.placeholder = 'Votre mot de passe',
    this.validator,
  });

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  /// Variable d'état indiquant si le mot de passe est actuellement visible en clair.
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    // Colonne contenant l'intitulé du champ et le TextFormField sécurisé.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Libellé du champ mot de passe.
        Text(
          widget.label,
          style: AppTheme.sansStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        // Champ de saisie masqué par défaut (obscureText).
        TextFormField(
          controller: widget.controller,
          obscureText: !_visible,
          style: AppTheme.sansStyle(fontSize: 12),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            // Icône cadenas à gauche du champ.
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: AppTheme.sage,
            ),
            // Bouton œil à droite permettant d'inverser la visibilité du mot de passe.
            suffixIcon: IconButton(
              onPressed: () => setState(() => _visible = !_visible),
              tooltip: _visible
                  ? 'Masquer le mot de passe'
                  : 'Afficher le mot de passe',
              icon: Icon(
                _visible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18,
                color: AppTheme.mutedForeground,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            // Bordures arrondies adaptées aux différents états du champ.
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.sage, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.destructive),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: AppTheme.destructive, width: 2),
            ),
          ),
          // Validation par défaut : non vide et au moins 6 caractères comme requis par Firebase.
          validator: widget.validator ??
              (value) {
                final text = value ?? '';
                if (text.isEmpty) {
                  return 'Veuillez saisir votre mot de passe.';
                }
                if (text.length < 6) {
                  return 'Mot de passe trop faible (6 caractères minimum).';
                }
                return null;
              },
        ),
      ],
    );
  }
}
