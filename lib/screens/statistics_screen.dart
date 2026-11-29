import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/providers/operations_provider.dart';
import 'package:sama_budget/utils/budget_calculs.dart';
import 'package:sama_budget/utils/formatters.dart';
import 'package:sama_budget/widgets/chart_legend.dart';
import 'package:sama_budget/widgets/insight_banner.dart';
import 'package:sama_budget/widgets/section_heading.dart';
import 'package:sama_budget/widgets/spending_donut_chart.dart';
import 'package:sama_budget/widgets/weekly_bar_chart.dart';

/// Écran de statistiques présentant la répartition des dépenses par catégorie
/// sous forme de graphique en anneau, ainsi que l'évolution hebdomadaire en barres.
class StatisticsScreen extends ConsumerWidget {
  /// Constructeur constant de l'écran des statistiques.
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observation du flux d'opérations financières depuis Riverpod.
    final operationsAsync = ref.watch(operationsProvider);

    return operationsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Text(
          'Impossible de charger les statistiques : $error',
          textAlign: TextAlign.center,
          style: AppTheme.sansStyle(
            fontSize: 13,
            color: AppTheme.destructive,
          ),
        ),
      ),
      data: (operations) {
        // Calcul des totaux globaux (revenus et dépenses ; 0 si liste vide).
        final totals = calculateTotals(operations);
        final expense = totals.expense;
        final income = totals.income;

        // Calcul des dépenses pour les trois catégories principales et regroupement du reste dans "Autres".
        final housing = spentForCategory(operations, 'Logement');
        final food = spentForCategory(operations, 'Alimentation');
        final study = spentForCategory(operations, 'Études');
        final other = math.max(expense - housing - food - study, 0);

        // Construction des 4 tranches colorées transmises au graphique en anneau et à sa légende.
        final slices = [
          ChartSlice(
            name: 'Logement',
            value: housing,
            color: AppTheme.chartHousing,
          ),
          ChartSlice(
            name: 'Alimentation',
            value: food,
            color: AppTheme.chartFood,
          ),
          ChartSlice(
            name: 'Études',
            value: study,
            color: AppTheme.chartStudy,
          ),
          ChartSlice(
            name: 'Autres',
            value: other,
            color: AppTheme.chartOther,
          ),
        ];

        // Fonction locale additionnant les dépenses comprises entre deux numéros de jour du mois.
        int sumForRange(int minDay, int maxDay) {
          int sum = 0;
          for (final op in operations) {
            if (op.amount >= 0) continue;
            final day = op.date.day;
            if (day >= minDay && day <= maxDay) {
              sum += -op.amount;
            }
          }
          return sum;
        }

        // Préparation des données des 4 semaines du mois pour le graphique en barres.
        final weeklyDays = [
          WeeklyBarData(label: '1–7', value: sumForRange(1, 7)),
          WeeklyBarData(label: '8–14', value: sumForRange(8, 14)),
          WeeklyBarData(label: '15–21', value: sumForRange(15, 21)),
          WeeklyBarData(label: '22–30', value: sumForRange(22, 31)),
        ];

        // Pourcentage des revenus ayant été consommé par les dépenses ce mois-ci.
        final usedIncomePercent =
            income > 0 ? ((expense / income) * 100).round() : 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Titre principal et sous-titre de l'écran.
            Text(
              'Statistiques',
              style: AppTheme.displayStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Votre mois en un coup d’œil · Novembre 2026',
              style: AppTheme.sansStyle(
                fontSize: 12,
                color: AppTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 24),
            // Section 1 : répartition par catégorie avec graphique en anneau et légende 2x2.
            const SectionHeading(title: 'Mes dépenses'),
            SpendingDonutChart(
              slices: slices,
              totalExpense: expense,
            ),
            ChartLegend(
              slices: slices,
              totalExpense: expense,
            ),
            // Bandeau résumant le solde disponible et la part des revenus utilisée (ou message si aucune opération).
            InsightBanner(
              title: '${formatMoney(income - expense)} de solde disponible',
              subtitle: operations.isEmpty
                  ? 'Aucune opération enregistrée ce mois-ci.'
                  : '$usedIncomePercent % de vos revenus utilisés ce mois-ci.',
            ),
            // Section 2 : évolution des dépenses sur les 4 semaines du mois.
            const SectionHeading(title: 'Dépenses par semaine'),
            WeeklyBarChart(days: weeklyDays),
          ],
        );
      },
    );
  }
}
