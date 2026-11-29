import 'package:web/web.dart' as web;

const String _storageKey = 'sama_budget_onboarding_seen_v1';

Future<bool> loadOnboardingSeen() async {
  try {
    return web.window.localStorage.getItem(_storageKey) == 'true';
  } catch (_) {
    return false;
  }
}

Future<void> saveOnboardingSeen() async {
  try {
    web.window.localStorage.setItem(_storageKey, 'true');
  } catch (_) {
    // Ignore les erreurs de stockage privé du navigateur.
  }
}

