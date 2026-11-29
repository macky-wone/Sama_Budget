import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/models/budget_limit.dart';
import 'package:sama_budget/models/constantes.dart';
import 'package:sama_budget/providers/budget_limits_provider.dart';
import 'package:sama_budget/widgets/auth_error_banner.dart';
import 'package:sama_budget/widgets/budget_dialog_container.dart';

/// Fenêtre modale permettant de créer ou de modifier un plafond de budget mensuel
/// par catégorie dans Cloud Firestore.
class BudgetFormDialog extends ConsumerStatefulWidget {
  /// Budget existant à modifier (`null` lors de la création d'un nouveau budget).
  final BudgetLimit? initialBudget;

  /// Catégories ayant déjà un budget défini (pour orienter le choix par défaut).
  final List<String> existingCategories;

  const BudgetFormDialog({
    super.key,
    this.initialBudget,
    this.existingCategories = const [],
  });

  @override
  ConsumerState<BudgetFormDialog> createState() => _BudgetFormDialogState();
}

class _BudgetFormDialogState extends ConsumerState<BudgetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _limitController;
  late String _selectedCategory;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialBudget != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialBudget;
    _limitController = TextEditingController(
      text: initial != null ? initial.limit.toString() : '',
    );

    if (initial != null) {
      _selectedCategory = initial.category;
    } else {
      // Par défaut, sélectionne la première catégorie de dépense qui n'a pas encore de budget.
      final available = expenseCategories
          .where((c) => !widget.existingCategories.contains(c))
          .toList();
      _selectedCategory =
          available.isNotEmpty ? available.first : expenseCategories.first;
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final parsedLimit = int.parse(_limitController.text.trim());

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref.read(budgetRepositoryProvider).saveBudget(
            category: _selectedCategory,
            limit: parsedLimit,
            previousId: widget.initialBudget?.id,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      final message =
          e is StateError ? e.message : 'Enregistrement impossible : $e';
      setState(() {
        _errorMessage = message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      ...expenseCategories,
      if (widget.initialBudget != null) widget.initialBudget!.category,
    }.toList();

    return BudgetDialogContainer(
      title: _isEditing ? 'Modifier le budget' : 'Nouveau budget',
      description: _isEditing
          ? 'Ajustez le plafond mensuel de cette catégorie.'
          : 'Définissez votre propre plafond mensuel par catégorie.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Catégorie',
              style: AppTheme.sansStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              style: AppTheme.sansStyle(fontSize: 13),
              dropdownColor: AppTheme.card,
              items: categories
                  .map(
                    (cat) => DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedCategory = val);
                }
              },
            ),
            const SizedBox(height: 15),
            Text(
              'Plafond mensuel (FCFA)',
              style: AppTheme.sansStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _limitController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: AppTheme.sansStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Ex. : 30000',
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Veuillez indiquer un plafond.';
                }
                final parsed = int.tryParse(text);
                if (parsed == null || parsed <= 0) {
                  return 'Entrez un montant supérieur à 0.';
                }
                if (parsed >= 1000000000) {
                  return 'Le montant doit être inférieur à 1 000 000 000.';
                }
                return null;
              },
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              AuthErrorBanner(message: _errorMessage!),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 45,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.primaryForeground,
                  shape: const StadiumBorder(),
                ),
                onPressed: _isSubmitting ? null : _submit,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                  size: 18,
                ),
                label: Text(
                  _isSubmitting
                      ? 'Enregistrement…'
                      : (_isEditing
                          ? 'Enregistrer les modifications'
                          : 'Créer le budget'),
                  style: AppTheme.sansStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryForeground,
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

