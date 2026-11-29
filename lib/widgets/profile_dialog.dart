import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/repositories/auth_repository.dart';
import 'package:sama_budget/widgets/budget_dialog_container.dart';

/// Fenêtre modale "Mon compte" affichant les informations de l'utilisateur Firebase connecté
/// (adresse e-mail et nom d'affichage s'il existe) et permettant de se déconnecter.
class ProfileDialog extends ConsumerWidget {
  /// Constructeur constant de la boîte de dialogue de profil.
  const ProfileDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observation du StreamProvider authUserProvider pour récupérer l'utilisateur Firebase.
    final authUserAsync = ref.watch(authUserProvider);
    final user =
        authUserAsync.asData?.value ?? ref.read(authRepositoryProvider).currentUser;

    // Extraction de l'adresse e-mail et du nom éventuel de l'utilisateur.
    final email = user?.email ?? '';
    final displayName = user?.displayName?.trim() ?? '';

    return BudgetDialogContainer(
      title: 'Mon compte',
      description: 'Votre espace SamaBudget',
      child: Column(
        children: [
          const SizedBox(height: 6),
          // Avatar circulaire en haut de la fiche profil.
          Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              color: AppTheme.secondary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 32,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          // Affichage du nom d'utilisateur définitif en titre principal de la fiche profil.
          Text(
            displayName.isNotEmpty ? displayName : 'Mon compte',
            textAlign: TextAlign.center,
            style: AppTheme.displayStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Compte SamaBudget',
            style: AppTheme.sansStyle(
              fontSize: 12,
              color: AppTheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 12),
          // Ligne affichant le nom d'utilisateur choisi à l'inscription.
          if (displayName.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppTheme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nom d’utilisateur',
                    style: AppTheme.sansStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      displayName,
                      textAlign: TextAlign.right,
                      style: AppTheme.sansStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Ligne affichant l'adresse e-mail de l'utilisateur connecté.
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'E-mail',
                  style: AppTheme.sansStyle(fontSize: 13),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    email.isNotEmpty ? email : 'Non renseigné',
                    textAlign: TextAlign.right,
                    style: AppTheme.sansStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Ligne affichant la devise utilisée dans l'application (FCFA).
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Devise de l’application',
                  style: AppTheme.sansStyle(fontSize: 13),
                ),
                Text(
                  'FCFA',
                  style: AppTheme.sansStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Note explicative sur les opérations gardées en mémoire locale pendant la session.
          Text(
            'Authentification Firebase active · Les opérations restent en mémoire pendant cette session.',
            textAlign: TextAlign.center,
            style: AppTheme.sansStyle(
              fontSize: 12,
              color: AppTheme.mutedForeground,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          // Bouton de déconnexion appelant authRepository.signOut().
          // Le flux authStateChanges notifie alors GoRouter qui redirige vers '/connexion'.
          SizedBox(
            width: double.infinity,
            height: 44,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.destructive,
                shape: const StadiumBorder(),
              ),
              onPressed: () async {
                // Fermeture de la fenêtre modale.
                Navigator.of(context).pop();
                // Déconnexion auprès de Firebase Authentication.
                await ref.read(authRepositoryProvider).signOut();
              },
              icon: const Icon(
                Icons.logout_rounded,
                size: 17,
                color: AppTheme.destructive,
              ),
              label: Text(
                'Se déconnecter',
                style: AppTheme.sansStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.destructive,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
