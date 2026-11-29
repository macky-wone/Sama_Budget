import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/providers/operations_provider.dart';
import 'package:sama_budget/utils/budget_calculs.dart';
import 'package:sama_budget/utils/formatters.dart';
import 'package:sama_budget/widgets/transaction_list.dart';

/// Écran d'historique complet des opérations financières avec filtrage par type
/// ("Tout", "Dépenses", "Revenus") et recherche textuelle instantanée.
class HistoryScreen extends ConsumerStatefulWidget {
  /// Constructeur constant de l'écran d'historique.
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// Filtre de type actuellement sélectionné ("Tout", "Dépenses" ou "Revenus").
  String _filter = 'Tout';

  /// Texte de recherche saisi par l'utilisateur pour filtrer par libellé, catégorie ou paiement.
  String _search = '';

  @override
  Widget build(BuildContext context) {
    // Observation du flux d'opérations Firestore via Riverpod.
    final operationsAsync = ref.watch(operationsProvider);
    final query = _search.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Titre principal de l'écran.
        Text(
          'Historique',
          style: AppTheme.displayStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        // Sous-titre indiquant le mois affiché.
        Text(
          'Vos opérations · Novembre 2026',
          style: AppTheme.sansStyle(
            fontSize: 12,
            color: AppTheme.mutedForeground,
          ),
        ),
        const SizedBox(height: 24),
        // Barre de sélection segmentée ("Tout", "Dépenses", "Revenus").
        GlassContainer(
          radius: 25,
          padding: const EdgeInsets.all(4),
          margin: const EdgeInsets.only(bottom: 20),
          child: Row(
            children: [
              for (final f in const ['Tout', 'Dépenses', 'Revenus'])
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: Container(
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            _filter == f ? AppTheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        f,
                        style: AppTheme.sansStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _filter == f
                              ? AppTheme.primaryForeground
                              : AppTheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Champ de recherche filtrant la liste à chaque frappe clavier.
        GlassContainer(
          radius: 22,
          child: TextField(
            onChanged: (value) => setState(() => _search = value),
            style: AppTheme.sansStyle(fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'Rechercher une opération…',
              filled: false,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 15),
        // Gestion des états AsyncValue du flux d'opérations Firestore.
        operationsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Impossible de charger les opérations : $error',
              textAlign: TextAlign.center,
              style: AppTheme.sansStyle(
                fontSize: 13,
                color: AppTheme.destructive,
              ),
            ),
          ),
          data: (operations) {
            // Filtrage combiné des opérations selon l'onglet actif et le mot-clé recherché.
            final filtered = operations.where((op) {
              final matchesFilter = _filter == 'Tout' ||
                  (_filter == 'Revenus' ? op.amount > 0 : op.amount < 0);
              if (!matchesFilter) return false;

              if (query.isEmpty) return true;
              final searchable =
                  '${op.label} ${op.category} ${op.method}'.toLowerCase();
              return searchable.contains(query);
            }).toList();

            // Calcul du solde correspondant uniquement aux opérations filtrées (0 si liste vide).
            final filteredTotals = calculateTotals(filtered);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ligne de synthèse indiquant le nombre d'opérations trouvées et leur solde cumulé.
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${filtered.length} opérations',
                        style: AppTheme.sansStyle(
                          fontSize: 11,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                      Text(
                        formatMoney(filteredTotals.balance),
                        style: AppTheme.sansStyle(
                          fontSize: 11,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                // Affichage de la liste des opérations filtrées, ou d'un message "Aucune opération" si la liste est vide.
                if (filtered.isNotEmpty)
                  TransactionList(operations: filtered)
                else
                  Padding(
                    padding: const EdgeInsets.all(30),
                    child: Text(
                      operations.isEmpty
                          ? 'Aucune opération'
                          : 'Aucune opération trouvée.',
                      textAlign: TextAlign.center,
                      style: AppTheme.sansStyle(
                        fontSize: 13,
                        color: AppTheme.mutedForeground,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
