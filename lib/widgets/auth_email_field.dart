import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';

/// Champ de saisie d'adresse e-mail stylisé avec icône d'enveloppe et validation de format.
class AuthEmailField extends StatelessWidget {
  /// Contrôleur permettant de lire et modifier le texte saisi.
  final TextEditingController controller;

  /// Intitulé affiché au-dessus du champ de saisie.
  final String label;

  /// Texte indicatif affiché lorsque le champ est vide.
  final String placeholder;

  /// Constructeur du champ e-mail d'authentification.
  const AuthEmailField({
    super.key,
    required this.controller,
    this.label = 'Adresse e-mail',
    this.placeholder = 'vous@exemple.com',
  });

  @override
  Widget build(BuildContext context) {
    // Colonne regroupant le libellé du champ et la zone de saisie TextFormField.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Libellé au-dessus du champ.
        Text(
          label,
          style: AppTheme.sansStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        // Champ de formulaire avec clavier adapté aux adresses e-mail.
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          style: AppTheme.sansStyle(fontSize: 12),
          decoration: InputDecoration(
            hintText: placeholder,
            // Icône enveloppe placée à gauche dans le champ.
            prefixIcon: const Icon(
              Icons.mail_outline_rounded,
              size: 18,
              color: AppTheme.sage,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            // Bordures arrondies selon l'état du champ (normal, focus, erreur).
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
          // Validation de la présence et du format de l'adresse e-mail.
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) {
              return 'Veuillez renseigner votre adresse e-mail.';
            }
            // Expression régulière vérifiant la présence d'un '@' et d'un domaine.
            final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
            if (!emailRegex.hasMatch(text)) {
              return 'Veuillez saisir une adresse e-mail valide.';
            }
            return null;
          },
        ),
      ],
    );
  }
}

