import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/configs/router.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/firebase_options.dart';
import 'package:sama_budget/utils/onboarding_storage.dart';
import 'package:sama_budget/widgets/glass_container.dart';

/// Point d'entrée principal asynchrone de l'application Flutter SamaBudget.
/// Initialise la liaison Flutter, Firebase et l'état de première ouverture avant de lancer l'application.
Future<void> main() async {
  // Garantit que le moteur Flutter est prêt avant d'appeler des plugins natifs comme Firebase.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Firebase avec la configuration générée pour la plateforme courante.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Vérifie si l'utilisateur a déjà vu l'écran de bienvenue lors d'une ouverture précédente.
  final onboardingSeen = await loadOnboardingSeen();

  // Lancement de l'application enveloppée dans ProviderScope pour activer Riverpod.
  runApp(
    ProviderScope(
      overrides: [
        onboardingSeenProvider.overrideWith(
          () => OnboardingSeenNotifier(onboardingSeen),
        ),
      ],
      child: const SamaBudgetApp(),
    ),
  );
}

/// Widget racine de l'application configurant [MaterialApp.router] avec le thème et GoRouter.
class SamaBudgetApp extends ConsumerWidget {
  /// Constructeur constant du widget racine.
  const SamaBudgetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observation du provider exposant la configuration GoRouter.
    final router = ref.watch(routerProvider);

    // Construction de l'application Material connectée au routeur et au thème visuel.
    return MaterialApp.router(
      title: 'SamaBudget',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      builder: (context, child) =>
          GlassBackground(child: child ?? const SizedBox.shrink()),
    );
  }
}
