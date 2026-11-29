import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/repositories/auth_repository.dart';
import 'package:sama_budget/widgets/auth_email_field.dart';
import 'package:sama_budget/widgets/auth_error_banner.dart';
import 'package:sama_budget/widgets/auth_layout.dart';
import 'package:sama_budget/widgets/auth_submit_button.dart';

/// Écran de mot de passe oublié envoyant un courriel de réinitialisation
/// via Firebase Authentication ([AuthRepository.sendPasswordResetEmail]).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  /// Constructeur constant de l'écran de mot de passe oublié.
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  /// Clé globale du formulaire pour valider l'adresse e-mail saisie.
  final _formKey = GlobalKey<FormState>();

  /// Contrôleur du champ de saisie de l'adresse e-mail.
  final _emailController = TextEditingController();

  /// Variable d'état indiquant si l'envoi de l'e-mail par Firebase est en cours.
  bool _pending = false;

  /// Indique si l'e-mail de réinitialisation a été envoyé avec succès.
  bool _sent = false;

  /// Message d'erreur éventuel affiché dans [AuthErrorBanner].
  String _error = '';

  @override
  void dispose() {
    // Libération du contrôleur de texte à la destruction de l'écran.
    _emailController.dispose();
    super.dispose();
  }

  /// Valide le formulaire et appelle [AuthRepository.sendPasswordResetEmail].
  Future<void> _handleSubmit() async {
    // Réinitialisation du message d'erreur.
    setState(() => _error = '');

    // Validation du format de l'adresse e-mail.
    if (!_formKey.currentState!.validate()) return;

    // Activation de l'indicateur de chargement.
    setState(() => _pending = true);
    final email = _emailController.text.trim();

    try {
      // Demande d'envoi du courriel de réinitialisation à Firebase.
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(email);

      // Vérification que le widget est toujours monté après l'attente.
      if (!mounted) return;

      // Bascule vers la vue de confirmation.
      setState(() {
        _sent = true;
      });
    } on FirebaseAuthException catch (e) {
      // Traduction du code d'erreur Firebase en message français.
      if (!mounted) return;
      setState(() {
        _error = mapFirebaseAuthErrorMessage(e.code);
      });
    } catch (_) {
      // Gestion de toute autre erreur imprévue.
      if (!mounted) return;
      setState(() {
        _error = 'Une erreur est survenue. Réessayez.';
      });
    } finally {
      // Arrêt de l'indicateur de chargement si le widget est toujours monté.
      if (mounted) {
        setState(() => _pending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Vue de confirmation affichée après l'envoi de l'e-mail de réinitialisation.
    if (_sent) {
      return AuthLayout(
        title: 'Lien envoyé',
        description: 'Vous pouvez maintenant consulter votre messagerie.',
        child: Column(
          children: [
            // Icône de confirmation verte sur fond vert sauge pâle.
            Container(
              width: 64,
              height: 64,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.paleSage,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                size: 30,
                color: AppTheme.primary,
              ),
            ),
            // Message de confirmation standard après la demande de réinitialisation.
            Text(
              'Si un compte existe pour cette adresse, un e-mail vient d\'être envoyé.',
              textAlign: TextAlign.center,
              style: AppTheme.sansStyle(
                fontSize: 12,
                color: AppTheme.mutedForeground,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 18),
            // Bouton principal pour retourner à l'écran de connexion ('/connexion').
            AuthSubmitButton(
              label: 'Retour à la connexion',
              onPressed: () => context.go('/connexion'),
            ),
          ],
        ),
      );
    }

    // Vue initiale : formulaire de saisie de l'adresse e-mail à récupérer.
    return AuthLayout(
      title: 'Mot de passe oublié ?',
      description:
          'Indiquez votre e-mail pour recevoir un lien de réinitialisation.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Champ e-mail avec validation.
            AuthEmailField(
              controller: _emailController,
            ),
            // Affichage du bandeau d'erreur si Firebase retourne une erreur.
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 15),
              AuthErrorBanner(message: _error),
            ],
            const SizedBox(height: 17),
            // Bouton d'envoi du lien avec indicateur de chargement pendant l'attente.
            AuthSubmitButton(
              label: _pending ? 'Envoi…' : 'Envoyer le lien',
              isLoading: _pending,
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: 12),
            // Bouton secondaire permettant de revenir à l'écran de connexion ('/connexion').
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  shape: const StadiumBorder(),
                ),
                onPressed: () => context.go('/connexion'),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 16,
                  color: AppTheme.primary,
                ),
                label: Text(
                  'Retour à la connexion',
                  style: AppTheme.sansStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
