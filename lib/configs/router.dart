import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sama_budget/repositories/auth_repository.dart';
import 'package:sama_budget/screens/budgets_screen.dart';
import 'package:sama_budget/screens/forgot_password_screen.dart';
import 'package:sama_budget/screens/history_screen.dart';
import 'package:sama_budget/screens/home_screen.dart';
import 'package:sama_budget/screens/login_screen.dart';
import 'package:sama_budget/screens/onboarding_screen.dart';
import 'package:sama_budget/screens/signup_screen.dart';
import 'package:sama_budget/screens/statistics_screen.dart';
import 'package:sama_budget/utils/onboarding_storage.dart';
import 'package:sama_budget/widgets/budget_shell.dart';

/// [ChangeNotifier] privé qui écoute le flux [authStateChanges] de Firebase
/// et notifie [GoRouter] à chaque connexion ou déconnexion pour réévaluer le `redirect`.
class _AuthRefresh extends ChangeNotifier {
  /// Abonnement au flux d'état d'authentification Firebase.
  late final StreamSubscription<User?> _subscription;

  /// Souscrit au flux [stream] et déclenche [notifyListeners] à chaque événement.
  _AuthRefresh(Stream<User?> stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  /// Permet de notifier manuellement le routeur (ex. : fin de l'onboarding).
  void notify() => notifyListeners();

  @override
  void dispose() {
    // Annulation propre de l'abonnement au flux avant de détruire le ChangeNotifier.
    _subscription.cancel();
    super.dispose();
  }
}

/// Provider exposant l'instance unique de [GoRouter] connectée à Firebase Authentication
/// et à l'état de première ouverture (écran de bienvenue).
final routerProvider = Provider<GoRouter>((ref) {
  // Récupération du dépôt d'authentification Firebase.
  final authRepository = ref.read(authRepositoryProvider);

  // Création de l'écouteur de rafraîchissement branché sur le flux authStateChanges.
  final authRefresh = _AuthRefresh(authRepository.authStateChanges);

  // Réévalue la redirection dès que l'utilisateur termine l'écran de bienvenue.
  ref.listen<bool>(onboardingSeenProvider, (_, _) {
    authRefresh.notify();
  });

  final initialOnboardingSeen = ref.read(onboardingSeenProvider);

  // Création unique du routeur GoRouter.
  final router = GoRouter(
    initialLocation: initialOnboardingSeen ? '/connexion' : '/bienvenue',
    refreshListenable: authRefresh,
    redirect: (context, state) {
      // Lecture de l'utilisateur Firebase actuellement connecté et de l'état d'onboarding.
      final isLoggedIn = authRepository.currentUser != null;
      final onboardingSeen = ref.read(onboardingSeenProvider);
      final path = state.uri.path;

      // Liste des routes publiques accessibles sans être authentifié.
      const publicPaths = {
        '/bienvenue',
        '/connexion',
        '/inscription',
        '/mot-de-passe-oublie',
      };

      final isPublicRoute = publicPaths.contains(path);

      // Si l'utilisateur n'est pas connecté et ouvre l'application pour la première fois,
      // on affiche d'abord l'écran de bienvenue avant l'écran de connexion.
      if (!isLoggedIn && !onboardingSeen) {
        return path == '/bienvenue' ? null : '/bienvenue';
      }

      // Si l'écran de bienvenue a déjà été vu et que l'utilisateur non connecté s'y trouve encore,
      // on l'envoie vers l'écran de connexion.
      if (!isLoggedIn && onboardingSeen && path == '/bienvenue') {
        return '/connexion';
      }

      // Si l'utilisateur n'est pas connecté et tente d'accéder à une page privée,
      // on le redirige vers l'écran de connexion.
      if (!isLoggedIn && !isPublicRoute) {
        return '/connexion';
      }

      // Si l'utilisateur est connecté et se trouve sur une page publique,
      // on le redirige automatiquement vers l'accueil.
      if (isLoggedIn && isPublicRoute) {
        return '/';
      }

      // Aucune redirection requise.
      return null;
    },
    routes: [
      // --- Route d'introduction lors de la première ouverture ---
      GoRoute(
        path: '/bienvenue',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // --- Routes publiques d'authentification ---
      GoRoute(
        path: '/connexion',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/inscription',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/mot-de-passe-oublie',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // --- Routes privées enveloppées dans la coque mobile BudgetShell ---
      ShellRoute(
        builder: (context, state, child) {
          return BudgetShell(
            currentLocation: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/historique',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/budgets',
            builder: (context, state) => const BudgetsScreen(),
          ),
          GoRoute(
            path: '/statistiques',
            builder: (context, state) => const StatisticsScreen(),
          ),
        ],
      ),
    ],
  );

  // Libération de l'écouteur de flux et du routeur lorsque le provider est détruit.
  ref.onDispose(() {
    authRefresh.dispose();
    router.dispose();
  });

  return router;
});
