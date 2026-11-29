import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/models/budget_limit.dart';
import 'package:sama_budget/repositories/auth_repository.dart';
import 'package:sama_budget/repositories/budget_repository.dart';

/// Provider exposant l'instance de [BudgetRepository] connectée à Firestore et Firebase Auth.
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
});

/// StreamProvider écoutant en temps réel les plafonds de budgets de l'utilisateur connecté dans Firestore.
final budgetLimitsStreamProvider = StreamProvider<List<BudgetLimit>>((ref) {
  ref.watch(authUserProvider);
  return ref.watch(budgetRepositoryProvider).watchBudgets();
});

/// Provider exposant la liste synchrone des budgets de l'utilisateur (vide par défaut, sans montant fixe codé en dur).
final budgetLimitsProvider = Provider<List<BudgetLimit>>((ref) {
  final asyncBudgets = ref.watch(budgetLimitsStreamProvider);
  return asyncBudgets.asData?.value ?? const [];
});
