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

/// Écran d'inscription permettant de créer un nouveau compte dans Firebase Authentication
/// avec un nom d'utilisateur choisi définitivement à l'inscription.
/// Une fois le compte créé, Firebase connecte directement l'utilisateur et le routeur redirige vers l'accueil.
class SignupScreen extends ConsumerStatefulWidget {
  /// Constructeur constant de l'écran d'inscription.
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  /// Clé globale associée au formulaire d'inscription pour déclencher la validation.
  final _formKey = GlobalKey<FormState>();

  /// Contrôleur pour le champ du nom d'utilisateur définitif.
  final _usernameController = TextEditingController();

  /// Contrôleur pour le champ d'adresse e-mail.
  final _emailController = TextEditingController();

  /// Contrôleur pour le champ du mot de passe principal.
  final _passwordController = TextEditingController();

  /// Contrôleur pour le champ de confirmation du mot de passe.
  final _confirmPasswordController = TextEditingController();

  /// Variable d'état indiquant si la création du compte auprès de Firebase est en cours.
  bool _pending = false;

  /// Message d'erreur éventuel affiché dans [AuthErrorBanner].
  String _error = '';

  @override
  void dispose() {
    // Libération des contrôleurs de texte à la destruction du widget.
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Valide les champs et crée le compte utilisateur via [AuthRepository.signUp].
  Future<void> _handleSubmit() async {
    // Effacement de l'erreur précédente.
    setState(() => _error = '');

    // Validation syntaxique des champs du formulaire (nom d'utilisateur, e-mail et mot de passe >= 6 caractères).
    if (!_formKey.currentState!.validate()) return;

    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Vérification que le mot de passe et sa confirmation sont identiques.
    if (password != confirmPassword) {
      setState(() {
        _error = 'Les deux mots de passe ne correspondent pas.';
      });
      return;
    }

    // Activation de l'indicateur de chargement.
    setState(() => _pending = true);

    try {
      // Création du compte dans Firebase Authentication avec son nom d'utilisateur définitif.
      await ref.read(authRepositoryProvider).signUp(
            email,
            password,
            username: username,
          );
    } on FirebaseAuthException catch (e) {
      // Conversion du code d'erreur Firebase en message français.
      if (!mounted) return;
      setState(() {
        _error = mapFirebaseAuthErrorMessage(e.code);
      });
    } catch (_) {
      // Gestion de toute autre erreur inattendue.
      if (!mounted) return;
      setState(() {
        _error = 'Une erreur est survenue. Réessayez.';
      });
    } finally {
      // Arrêt de l'indicateur de chargement si l'écran est toujours monté.
      if (mounted) {
        setState(() => _pending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Créez votre compte',
      description:
          'Quelques secondes suffisent pour commencer à mieux gérer votre budget.',
      // Pied de page permettant de retourner vers l'écran de connexion ('/connexion').
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Déjà un compte ? ',
            style: AppTheme.sansStyle(
              fontSize: 11,
              color: AppTheme.mutedForeground,
            ),
          ),
          GestureDetector(
            onTap: () => context.go('/connexion'),
            child: Text(
              'Se connecter',
              style: AppTheme.sansStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Champ de saisie du nom d'utilisateur choisi uniquement à l'inscription (définitif).
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nom d’utilisateur (définitif)',
                  style: AppTheme.sansStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _usernameController,
                  textCapitalization: TextCapitalization.words,
                  autocorrect: false,
                  style: AppTheme.sansStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Ex. : Macky',
                    prefixIcon: const Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: AppTheme.sage,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppTheme.sage, width: 2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.destructive),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.destructive,
                        width: 2,
                      ),
                    ),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return 'Veuillez choisir un nom d’utilisateur.';
                    }
                    if (text.length < 2) {
                      return 'Le nom doit contenir au moins 2 caractères.';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 17),
            // Champ de saisie de l'adresse e-mail.
            AuthEmailField(
              controller: _emailController,
            ),
            const SizedBox(height: 17),
            // Champ de saisie du mot de passe (6 caractères minimum comme Firebase).
            AuthPasswordField(
              controller: _passwordController,
              placeholder: '6 caractères minimum',
            ),
            const SizedBox(height: 17),
            // Champ de confirmation du mot de passe.
            AuthPasswordField(
              controller: _confirmPasswordController,
              label: 'Confirmer le mot de passe',
              placeholder: 'Répétez votre mot de passe',
            ),
            // Bandeau d'erreur affiché si Firebase refuse la création ou si les mots de passe diffèrent.
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 15),
              AuthErrorBanner(message: _error),
            ],
            const SizedBox(height: 17),
            // Bouton de validation désactivé avec indicateur de chargement pendant l'attente.
            AuthSubmitButton(
              label: _pending ? 'Création…' : 'Créer mon compte',
              isLoading: _pending,
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: 14),
            // Mention d'information sur l'usage personnel de l'application.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'En créant un compte, vous acceptez d’utiliser SamaBudget pour votre gestion personnelle.',
                textAlign: TextAlign.center,
                style: AppTheme.sansStyle(
                  fontSize: 9,
                  color: AppTheme.mutedForeground,
                  height: 1.55,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
