import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dépôt (Repository) encapsulant les appels à [FirebaseAuth]
/// pour l'inscription, la connexion, la déconnexion et la réinitialisation du mot de passe.
class AuthRepository {
  /// Instance interne de [FirebaseAuth] utilisée pour toutes les opérations.
  final FirebaseAuth _firebaseAuth;

  /// Constructeur permettant d'injecter une instance de [FirebaseAuth] ou d'utiliser l'instance par défaut.
  AuthRepository({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  /// Flux émettant l'utilisateur courant à chaque connexion, déconnexion ou mise à jour du profil.
  Stream<User?> get authStateChanges => _firebaseAuth.userChanges();

  /// Utilisateur Firebase actuellement connecté (`null` si déconnecté).
  User? get currentUser => _firebaseAuth.currentUser;

  /// Crée un nouveau compte utilisateur dans Firebase avec son nom d'utilisateur définitif,
  /// son e-mail et son mot de passe.
  /// Firebase connecte automatiquement l'utilisateur après la création du compte.
  Future<UserCredential> signUp(
    String email,
    String password, {
    required String username,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final trimmedUsername = username.trim();
    if (trimmedUsername.isNotEmpty && credential.user != null) {
      await credential.user!.updateDisplayName(trimmedUsername);
      await credential.user!.reload();
    }
    return credential;
  }

  /// Connecte un utilisateur existant avec son adresse e-mail et son mot de passe.
  Future<UserCredential> signIn(String email, String password) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Envoie un courriel de réinitialisation de mot de passe via Firebase.
  Future<void> sendPasswordResetEmail(String email) {
    return _firebaseAuth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  /// Déconnecte l'utilisateur actuellement authentifié.
  Future<void> signOut() {
    return _firebaseAuth.signOut();
  }
}

/// Convertit le code d'une [FirebaseAuthException] en un message d'erreur clair en français.
String mapFirebaseAuthErrorMessage(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'E-mail ou mot de passe incorrect.';
    case 'email-already-in-use':
      return 'Un compte existe déjà avec cet e-mail.';
    case 'weak-password':
      return 'Mot de passe trop faible (6 caractères minimum).';
    case 'invalid-email':
      return 'Adresse e-mail invalide.';
    case 'network-request-failed':
      return 'Pas de connexion internet.';
    case 'too-many-requests':
      return 'Trop de tentatives, réessayez plus tard.';
    default:
      return 'Une erreur est survenue. Réessayez.';
  }
}

/// Provider exposant l'instance de [AuthRepository] au reste de l'application.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

/// StreamProvider exposant le flux de l'utilisateur Firebase connecté ([User?]).
final authUserProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

