import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/repositories/auth_repository.dart';
import 'package:sama_budget/widgets/add_operation_dialog.dart';
import 'package:sama_budget/widgets/alerts_dialog.dart';
import 'package:sama_budget/widgets/bottom_nav_item.dart';
import 'package:sama_budget/widgets/profile_dialog.dart';

/// Coque mobile commune aux écrans authentifiés (Accueil, Historique, Budgets, Statistiques).
/// Comprend l'en-tête (avatar Profil, salutation, cloche Alertes), le contenu défilant,
/// le bandeau de confirmation d'ajout et la barre de navigation inférieure avec le bouton "+".
class BudgetShell extends ConsumerStatefulWidget {
  /// Écran enfant correspondant à l'onglet actif injecté par [ShellRoute].
  final Widget child;

  /// Chemin de la route actuelle permettant de mettre en surbrillance l'onglet actif.
  final String currentLocation;

  /// Constructeur de la coque principale.
  const BudgetShell({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  @override
  ConsumerState<BudgetShell> createState() => _BudgetShellState();
}

class _BudgetShellState extends ConsumerState<BudgetShell> {
  /// Variable d'état indiquant si le bandeau flottant "Opération ajoutée" doit être affiché.
  bool _showSavedBanner = false;

  /// Ouvre la fenêtre modale d'ajout d'opération et affiche le bandeau de confirmation en cas d'ajout.
  void _openAddOperationDialog() {
    setState(() => _showSavedBanner = false);
    showDialog<bool>(
      context: context,
      builder: (context) => const AddOperationDialog(),
    ).then((added) {
      // Si une opération a été enregistrée et que le widget est toujours monté, on affiche le bandeau.
      if (added == true && mounted) {
        setState(() => _showSavedBanner = true);
      }
    });
  }

  /// Ouvre la fenêtre modale "Mon compte" (profil et déconnexion).
  void _openProfileDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => const ProfileDialog(),
    );
  }

  /// Ouvre la fenêtre modale "Mes alertes" sur l'état des budgets.
  void _openAlertsDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => const AlertsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUserAsync = ref.watch(authUserProvider);
    final user =
        authUserAsync.asData?.value ?? ref.read(authRepositoryProvider).currentUser;
    final username = user?.displayName?.trim() ?? '';

    // Structure générale avec SafeArea protégeant le haut de l'écran de l'encoche du téléphone.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Zone principale défilante centrée et limitée à 480 pixels de largeur.
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SizedBox(
                  height: double.infinity,
                  child: SingleChildScrollView(
                    // Marge basse de 130 pixels pour qu'aucun élément ne soit caché sous la barre du bas.
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // En-tête supérieur : bouton profil, message de bienvenue avec e-mail et bouton alertes.
                        Padding(
                          padding: const EdgeInsets.only(top: 25, bottom: 27),
                          child: Row(
                            children: [
                              // Bouton circulaire Avatar ouvrant la modale "Mon compte".
                              Semantics(
                                label: 'Ouvrir mon compte',
                                button: true,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(25),
                                  onTap: _openProfileDialog,
                                  child: GlassContainer(
                                    circle: true,
                                    width: 43,
                                    height: 43,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.person_outline_rounded,
                                      size: 19,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Affichage du nom d'utilisateur et du sous-titre "Chaque franc compte.".
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      username.isNotEmpty
                                          ? username
                                          : 'Mon compte',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.sansStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Chaque franc compte.',
                                      style: AppTheme.sansStyle(
                                        fontSize: 11,
                                        color: AppTheme.mutedForeground,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Bouton circulaire Cloche avec pastille orange ouvrant la modale "Mes alertes".
                              Semantics(
                                label: 'Ouvrir les alertes',
                                button: true,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(22),
                                  onTap: _openAlertsDialog,
                                  child: GlassContainer(
                                    circle: true,
                                    width: 41,
                                    height: 41,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Icon(
                                          Icons.notifications_none_rounded,
                                          size: 20,
                                          color: AppTheme.primary,
                                        ),
                                        Positioned(
                                          top: 10,
                                          right: 11,
                                          child: Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              color: AppTheme.warning,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppTheme.card,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Affichage de l'écran actif (Accueil, Historique, Budgets ou Statistiques).
                        widget.child,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bandeau flottant de confirmation affiché après l'ajout d'une opération.
            if (_showSavedBanner)
              Positioned(
                bottom: 110,
                left: 22,
                right: 22,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.secondary,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: AppTheme.floatingShadow,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Opération ajoutée',
                            style: AppTheme.sansStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primary,
                            ),
                          ),
                          // Bouton permettant de refermer manuellement le bandeau de confirmation.
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () =>
                                setState(() => _showSavedBanner = false),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Barre de navigation fixe en bas de l'écran avec ses 4 onglets et le bouton "+".
            Positioned(
              bottom: 14 + MediaQuery.of(context).padding.bottom,
              left: 12,
              right: 12,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    clipBehavior: Clip.none,
                    children: [
                      // Fond blanc arrondi de la barre de navigation inférieure.
                      GlassContainer(
                        radius: 32,
                        sigma: 24,
                        whiteOpacity: 0.62,
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Row(
                          children: [
                            // Onglet 1 : navigation vers l'écran d'accueil ('/').
                            Expanded(
                              child: BottomNavItem(
                                label: 'Accueil',
                                icon: Icons.home_outlined,
                                activeIcon: Icons.home_rounded,
                                isActive: widget.currentLocation == '/',
                                onTap: () => context.go('/'),
                              ),
                            ),
                            // Onglet 2 : navigation vers l'historique des opérations ('/historique').
                            Expanded(
                              child: BottomNavItem(
                                label: 'Historique',
                                icon: Icons.history_rounded,
                                activeIcon: Icons.history_rounded,
                                isActive:
                                    widget.currentLocation == '/historique',
                                onTap: () => context.go('/historique'),
                              ),
                            ),
                            // Espace central réservé au bouton flottant "+".
                            const SizedBox(width: 68),
                            // Onglet 3 : navigation vers le suivi des budgets ('/budgets').
                            Expanded(
                              child: BottomNavItem(
                                label: 'Budgets',
                                icon: Icons.account_balance_wallet_outlined,
                                activeIcon:
                                    Icons.account_balance_wallet_rounded,
                                isActive: widget.currentLocation == '/budgets',
                                onTap: () => context.go('/budgets'),
                              ),
                            ),
                            // Onglet 4 : navigation vers les graphiques de statistiques ('/statistiques').
                            Expanded(
                              child: BottomNavItem(
                                label: 'Statistiques',
                                icon: Icons.insights_rounded,
                                activeIcon: Icons.insights_rounded,
                                isActive:
                                    widget.currentLocation == '/statistiques',
                                onTap: () => context.go('/statistiques'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Bouton central "+" surélevé ouvrant la modale d'ajout d'opération.
                      Positioned(
                        top: -14,
                        child: Semantics(
                          label: 'Ajouter une opération',
                          button: true,
                          child: GestureDetector(
                            onTap: _openAddOperationDialog,
                            child: Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  width: 3,
                                ),
                                boxShadow: AppTheme.floatingShadow,
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 26,
                                color: AppTheme.primaryForeground,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
