import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/models/operation.dart';
import 'package:sama_budget/repositories/auth_repository.dart';
import 'package:sama_budget/repositories/operation_repository.dart';

/// Provider exposant l'instance de [OperationRepository] connectée à Firestore et Firebase Auth.
final operationRepositoryProvider = Provider<OperationRepository>((ref) {
  return OperationRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
});

/// StreamProvider exposant en temps réel la liste des opérations financières
/// de l'utilisateur connecté depuis Cloud Firestore.
final operationsProvider = StreamProvider<List<Operation>>((ref) {
  // On écoute les changements de session pour réinitialiser le flux Firestore
  // lors d'une connexion, d'une déconnexion ou d'un changement de compte.
  ref.watch(authUserProvider);
  return ref.watch(operationRepositoryProvider).watchOperations();
});
