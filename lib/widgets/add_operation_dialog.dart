import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/models/constantes.dart';
import 'package:sama_budget/models/operation.dart';
import 'package:sama_budget/providers/operations_provider.dart';
import 'package:sama_budget/widgets/auth_error_banner.dart';
import 'package:sama_budget/widgets/budget_dialog_container.dart';

/// Fenêtre modale permettant d'ajouter ou de modifier une opération financière
/// (dépense ou revenu) dans Cloud Firestore avec validation des champs.
class AddOperationDialog extends ConsumerStatefulWidget {
  /// Opération existante à modifier (`null` pour un ajout).
  final Operation? initialOperation;

  /// Constructeur constant de la modale d'opération.
  const AddOperationDialog({
    super.key,
    this.initialOperation,
  });

  @override
  ConsumerState<AddOperationDialog> createState() => _AddOperationDialogState();
}

class _AddOperationDialogState extends ConsumerState<AddOperationDialog> {
  /// Clé globale permettant de valider le formulaire avant l'enregistrement.
  final _formKey = GlobalKey<FormState>();

  /// Contrôleur du champ numérique pour le montant en FCFA.
  late final TextEditingController _amountController;

  /// Contrôleur du champ texte pour le libellé de l'opération.
  late final TextEditingController _labelController;

  /// Contrôleur affichant la date sélectionnée au format AAAA-MM-JJ.
  late final TextEditingController _dateController;

  /// Date sélectionnée pour l'opération (initialisée à [DateTime.now]).
  late DateTime _selectedDate;

  /// Indique si l'utilisateur saisit une dépense (`true`) ou un revenu (`false`).
  late bool _isExpense;

  /// Catégorie actuellement sélectionnée dans la liste déroulante.
  late String _selectedCategory;

  /// Moyen de paiement actuellement sélectionné.
  late String _selectedMethod;

  /// Indique si l'enregistrement Firestore est en cours.
  bool _isSubmitting = false;

  /// Message d'erreur éventuel affiché dans la modale en cas d'échec Firestore.
  String? _errorMessage;

  bool get _isEditing => widget.initialOperation != null;

  /// Formate une instance de [DateTime] en chaîne `AAAA-MM-JJ` pour l'affichage du champ date.
  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialOperation;
    if (initial != null) {
      _isExpense = initial.isExpense;
      _amountController = TextEditingController(
        text: initial.amount.abs().toString(),
      );
      _labelController = TextEditingController(text: initial.label);
      _selectedDate = DateTime(
        initial.date.year,
        initial.date.month,
        initial.date.day,
      );
      _dateController = TextEditingController(
        text: _formatIsoDate(_selectedDate),
      );
      _selectedCategory = initial.category;
      _selectedMethod = paymentMethods.contains(initial.method)
          ? initial.method
          : paymentMethods.first;
    } else {
      final now = DateTime.now();
      _isExpense = true;
      _amountController = TextEditingController();
      _labelController = TextEditingController();
      _selectedDate = DateTime(now.year, now.month, now.day);
      _dateController = TextEditingController(
        text: _formatIsoDate(_selectedDate),
      );
      _selectedCategory = expenseCategories.first;
      _selectedMethod = paymentMethods.first;
    }
  }

  @override
  void dispose() {
    // Libération des contrôleurs de texte à la fermeture de la modale.
    _amountController.dispose();
    _labelController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  /// Bascule entre le mode "Dépense" et le mode "Revenu" et met à jour la catégorie par défaut.
  void _switchKind(bool expense) {
    if (_isExpense == expense) return;
    setState(() {
      _isExpense = expense;
      _selectedCategory =
          _isExpense ? expenseCategories.first : incomeCategories.first;
    });
  }

  /// Ouvre le sélecteur de date natif de Flutter pour choisir la date de l'opération.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    // Vérification que le widget est toujours monté après l'attente de la boîte de dialogue.
    if (!mounted) return;
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        _dateController.text = _formatIsoDate(_selectedDate);
      });
    }
  }

  /// Valide le formulaire, enregistre ou met à jour l'opération dans Firestore via [operationRepositoryProvider]
  /// et ferme la modale en cas de succès.
  Future<void> _submit() async {
    // Si un enregistrement est en cours ou si un champ est invalide, on interrompt l'envoi.
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    // Conversion du montant saisi en entier positif, puis application du signe (− pour dépense).
    final parsedAmount = int.parse(_amountController.text.trim());
    final signedAmount = _isExpense ? -parsedAmount : parsedAmount;
    // Pour une dépense, on utilise le libellé saisi ; pour un revenu, on utilise directement le nom de la catégorie (ex. : "Bourse").
    final effectiveLabel =
        _isExpense ? _labelController.text.trim() : _selectedCategory;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        await ref.read(operationRepositoryProvider).updateOperation(
              id: widget.initialOperation!.id,
              label: effectiveLabel,
              amount: signedAmount,
              category: _selectedCategory,
              method: _selectedMethod,
              date: _selectedDate,
            );
      } else {
        await ref.read(operationRepositoryProvider).addOperation(
              label: effectiveLabel,
              amount: signedAmount,
              category: _selectedCategory,
              method: _selectedMethod,
              date: _selectedDate,
            );
      }

      // Fermeture de la modale en renvoyant true.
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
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
    // Sélection de la liste de catégories selon le type d'opération choisi.
    final baseCategories = _isExpense ? expenseCategories : incomeCategories;
    final categories = <String>{
      ...baseCategories,
      _selectedCategory,
    }.toList();

    return BudgetDialogContainer(
      title: _isEditing ? 'Modifier l’opération' : 'Nouvelle opération',
      description: _isEditing
          ? 'Ajustez les détails de cette opération.'
          : 'Un petit geste pour garder le cap.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sélecteur segmenté permettant de choisir entre "Dépense" et "Revenu".
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.muted,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentedOption(
                      label: 'Dépense',
                      selected: _isExpense,
                      onTap: () => _switchKind(true),
                    ),
                  ),
                  Expanded(
                    child: _SegmentedOption(
                      label: 'Revenu',
                      selected: !_isExpense,
                      onTap: () => _switchKind(false),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            // Champ de saisie du montant en FCFA avec validation numérique (> 0 et < 1 000 000 000).
            _FieldLabel(
              label: 'Montant (FCFA)',
              child: TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                style: AppTheme.sansStyle(fontSize: 13),
                decoration: const InputDecoration(
                  hintText: '0',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Veuillez indiquer un montant.';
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
            ),
            // Champ de saisie du libellé descriptif affiché uniquement pour une dépense.
            if (_isExpense) ...[
              const SizedBox(height: 15),
              _FieldLabel(
                label: 'Libellé',
                child: TextFormField(
                  controller: _labelController,
                  style: AppTheme.sansStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Ex. : Déjeuner au campus',
                  ),
                  validator: (value) {
                    if (_isExpense && (value == null || value.trim().isEmpty)) {
                      return 'Veuillez saisir un libellé.';
                    }
                    return null;
                  },
                ),
              ),
            ],
            const SizedBox(height: 15),
            // Liste déroulante de sélection de la catégorie.
            _FieldLabel(
              label: 'Catégorie',
              child: DropdownButtonFormField<String>(
                key: ValueKey('$_isExpense-$_selectedCategory'),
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
            ),
            const SizedBox(height: 15),
            // Ligne regroupant côte à côte le moyen de paiement et la date.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Liste déroulante du moyen de paiement.
                Expanded(
                  child: _FieldLabel(
                    label: 'Paiement',
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedMethod,
                      isExpanded: true,
                      style: AppTheme.sansStyle(fontSize: 12),
                      dropdownColor: AppTheme.card,
                      items: paymentMethods
                          .map(
                            (m) => DropdownMenuItem<String>(
                              value: m,
                              child: Text(
                                m,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedMethod = val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Champ date en lecture seule ouvrant le calendrier au clic.
                Expanded(
                  child: _FieldLabel(
                    label: 'Date',
                    child: TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      style: AppTheme.sansStyle(fontSize: 12),
                      decoration: const InputDecoration(
                        suffixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Date requise.';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
              ],
            ),
            // Affichage du bandeau d'erreur existant en cas d'échec Firestore (ex. : "Action non autorisée").
            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              AuthErrorBanner(message: _errorMessage!),
            ],
            const SizedBox(height: 20),
            // Bouton principal d'enregistrement ou de mise à jour de l'opération.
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
                          : 'Ajouter l’opération'),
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

/// Sous-widget privé associant un intitulé en gras au-dessus d'un champ de formulaire.
class _FieldLabel extends StatelessWidget {
  final String label;
  final Widget child;

  const _FieldLabel({
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.sansStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        child,
      ],
    );
  }
}

/// Sous-widget privé représentant un bouton du sélecteur segmenté ("Dépense" / "Revenu").
class _SegmentedOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentedOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          label,
          style: AppTheme.sansStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? AppTheme.primaryForeground : AppTheme.primary,
          ),
        ),
      ),
    );
  }
}
