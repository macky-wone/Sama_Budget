import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/utils/onboarding_storage_stub.dart'
    if (dart.library.io) 'package:sama_budget/utils/onboarding_storage_io.dart'
    if (dart.library.js_interop) 'package:sama_budget/utils/onboarding_storage_web.dart'
    as impl;

/// Charge depuis le stockage local de la plateforme si l'écran de bienvenue a déjà été vu.
Future<bool> loadOnboardingSeen() => impl.loadOnboardingSeen();

/// Enregistre dans le stockage local que l'utilisateur a terminé ou passé l'écran de bienvenue.
Future<void> saveOnboardingSeen() => impl.saveOnboardingSeen();

/// Notifier conservant en mémoire l'état de complétion de l'écran de bienvenue.
class OnboardingSeenNotifier extends Notifier<bool> {
  final bool _initialValue;

  OnboardingSeenNotifier([this._initialValue = false]);

  @override
  bool build() => _initialValue;

  /// Marque l'écran de bienvenue comme vu et persiste ce choix localement.
  Future<void> completeOnboarding() async {
    state = true;
    await saveOnboardingSeen();
  }
}

/// Provider exposant si l'utilisateur a déjà vu l'écran d'introduction.
final onboardingSeenProvider =
    NotifierProvider<OnboardingSeenNotifier, bool>(OnboardingSeenNotifier.new);

