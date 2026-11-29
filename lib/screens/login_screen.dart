import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/repositories/auth_repository.dart';
import 'package:sama_budget/widgets/auth_email_field.dart';
import 'package:sama_budget/widgets/auth_error_banner.dart';
import 'package:sama_budget/widgets/auth_layout.dart';
import 'package:sama_budget/widgets/auth_password_field.dart';
import 'package:sama_budget/widgets/auth_submit_button.dart';

/// Écran de connexion permettant à l'utilisateur de s'authentifier auprès de Firebase
/// avec son adresse e-mail et son mot de passe.
class LoginScreen extends ConsumerStatefulWidget {
  /// Constructeur constant de l'écran de connexion.
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  /// Clé globale permettant de déclencher la validation du formulaire.
  final _formKey = GlobalKey<FormState>();

  /// Contrôleur du champ de saisie de l'adresse e-mail.
  final _emailController = TextEditingController();

  /// Contrôleur du champ de saisie du mot de passe.
  final _passwordController = TextEditingController();

  /// Variable d'état indiquant si la requête de connexion Firebase est en cours.
  bool _pending = false;

  /// Message d'erreur en français affiché dans [AuthErrorBanner] en cas d'échec.
  String _error = '';

  @override
  void dispose() {
    // Libération des contrôleurs de texte à la destruction de l'écran.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Valide le formulaire et appelle [AuthRepository.signIn] en interceptant les erreurs Firebase.
  Future<void> _handleSubmit() async {
    // Réinitialisation du message d'erreur avant la tentative.
    setState(() => _error = '');

    // Vérification des validateurs des champs e-mail et mot de passe.
    if (!_formKey.currentState!.validate()) return;

    // Activation de l'indicateur de chargement pour désactiver le bouton.
    setState(() => _pending = true);

    try {
      // Appel à Firebase Authentication via le dépôt fourni par Riverpod.
      // En cas de succès, le flux authStateChanges notifie GoRouter qui redirige seul vers '/'.
      await ref.read(authRepositoryProvider).signIn(
            _emailController.text.trim(),
            _passwordController.text,
          );
    } on FirebaseAuthException catch (e) {
      // Traduction du code d'erreur Firebase en message explicite en français.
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
      // Désactivation de l'indicateur de chargement si le widget est toujours monté.
      if (mounted) {
        setState(() => _pending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mise en page commune aux écrans d'authentification.
    return AuthLayout(
      title: 'Ravi de vous revoir',
      description: 'Connectez-vous pour suivre vos dépenses et garder le cap.',
      // Pied de page permettant de naviguer vers l'écran d'inscription ('/inscription').
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Pas encore de compte ? ',
            style: AppTheme.sansStyle(
              fontSize: 11,
              color: AppTheme.mutedForeground,
            ),
          ),
          GestureDetector(
            onTap: () => context.go('/inscription'),
            child: Text(
              'Créer un compte',
              style: AppTheme.sansStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
      // Formulaire principal de connexion.
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Champ de saisie de l'adresse e-mail.
            AuthEmailField(
              controller: _emailController,
            ),
            const SizedBox(height: 17),
            // Champ de saisie du mot de passe (6 caractères minimum).
            AuthPasswordField(
              controller: _passwordController,
            ),
            const SizedBox(height: 11),
            // Lien aligné à droite menant vers l'écran de mot de passe oublié ('/mot-de-passe-oublie').
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => context.go('/mot-de-passe-oublie'),
                child: Text(
                  'Mot de passe oublié ?',
                  style: AppTheme.sansStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ),
            // Affichage conditionnel du bandeau d'erreur si la connexion est refusée.
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 15),
              AuthErrorBanner(message: _error),
            ],
            const SizedBox(height: 17),
            // Bouton de soumission désactivé avec spinner pendant l'attente.
            AuthSubmitButton(
              label: _pending ? 'Connexion…' : 'Se connecter',
              isLoading: _pending,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
